import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, MetaData, Table, Column, Integer, String, update, select
from sqlalchemy.orm import sessionmaker
from datetime import datetime
import logging

# Load environment
load_dotenv()
DATABASE_URL = os.getenv("DATABASE_URL")  # назва змінної в .env
DEBUG = os.getenv("DEBUG", "False").lower() == "true"
LOG_FILE = os.getenv("LOG_FILE", "bot.log")

# Logging
if DEBUG:
    # У DEBUG включаємо логування
    handlers = [logging.StreamHandler()]  # лог у консоль
    handlers.append(logging.FileHandler(LOG_FILE, encoding="utf-8"))  # лог у файл (можна закоментити)
    
    logging.basicConfig(
        level=logging.DEBUG,
        format="%(asctime)s [%(levelname)s] %(message)s",
        handlers=handlers
    )
else:
    # Без DEBUG — тільки помилки в файл
    handlers = [logging.FileHandler(LOG_FILE, encoding="utf-8")]
    logging.basicConfig(
        level=logging.ERROR,  # тільки ERROR і CRITICAL
        format="%(asctime)s [%(levelname)s] %(message)s",
        handlers=handlers
    )
# -----------------------------
# Database
# -----------------------------
engine = create_engine(DATABASE_URL, pool_pre_ping=True)
metadata = MetaData()
SessionLocal = sessionmaker(bind=engine)

# Таблиця просто для доступу, без створення
promo_queue = Table("promo_queue", metadata, autoload_with=engine)

logging.info("DB connected. Debug mode is %s", DEBUG)
def archive_daily():
    session = SessionLocal()
    try:
        # Вибираємо всі рядки, які в черзі pending/consumed та статус on/off
        rows = session.execute(
            select(promo_queue)
            .where(promo_queue.c.queue_state.in_(["pending", "consumed"]))
            .order_by(promo_queue.c.created_at.asc())
        ).fetchall()

        if not rows:
            logging.info("No rows to archive.")
            return

        for r in rows:
            old_state = f"{r.status}/{r.queue_state}"
            logging.debug(f"Archiving {r.uid_name} with state {old_state}")

            session.execute(
                update(promo_queue)
                .where(promo_queue.c.id == r.id)
                .values(
                    queue_state='archive',
                    uidprev_state=old_state,
                    status='off'  # щоденний перекур/статус вимкнений
                )
            )

        session.commit()
        logging.info(f"Archive completed. Total rows: {len(rows)}")

    except Exception:
        session.rollback()
        logging.exception("Error in archive_daily")
    finally:
        session.close()
