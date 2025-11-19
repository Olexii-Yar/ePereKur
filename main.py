import os
import random
import logging
from dotenv import load_dotenv
from aiogram import Bot, Dispatcher, types
from aiogram.utils import executor
from aiogram.types import InlineKeyboardMarkup, InlineKeyboardButton
from db import SessionLocal, promo_queue, DEBUG
from sqlalchemy import insert, select, update
from typing import Tuple

load_dotenv()

BOT_TOKEN = os.getenv("BOT_TOKEN")
bot = Bot(token=BOT_TOKEN, parse_mode=types.ParseMode.HTML)
dp = Dispatcher(bot)

# UID Names
UID_NAMES = ['Aero','Pixel','Quantum','Flux','Sky','Lumi','Echo','Star','Neo']
ADMIN_IDS = [459639631, 147421462]

def get_debug_tag(user_key: int) -> Tuple[str, int]:
    """
    Повертає тег [DEBUG] та числовий прапорець для адмінів.
    Для адмінів: (" [DEBUG]", 1)
    Для звичайних користувачів: ("", 0)
    """
    if user_key in ADMIN_IDS:
        return " [DEBUG]", 1
    return "", 0

def generate_uid_name():
    name = random.choice(UID_NAMES)
    suffix = random.randint(10, 99)
    return f"{name}_{suffix}"

def create_user_if_not_exists(user_key: int):
    session = SessionLocal()
    try:
        existing = session.execute(
            select(promo_queue).where(promo_queue.c.user_key == user_key)
        ).first()
        if existing:
            return existing.uid_name  # <-- без .promo_queue

        new_uid = generate_uid_name()
        stmt = insert(promo_queue).values(
            user_key=user_key,
            uid_name=new_uid,
            status='on',
            queue_state='pending'
        )
        session.execute(stmt)
        session.commit()
        return new_uid

    except Exception:
        session.rollback()
        logging.exception("Error in create_user_if_not_exists")
        return None
    finally:
        session.close()

# Queue Functions
async def view_queue(user_key: int):
    session = SessionLocal()
    debug_tag, debug_flag = get_debug_tag(user_key)
    try:
        rows = session.execute(
            select(promo_queue)
            .where(promo_queue.c.status.in_(["on", "off"]))
            .where(promo_queue.c.queue_state.in_(["pending", "consumed"]))
            .order_by(promo_queue.c.status.desc(), promo_queue.c.created_at.asc())
        ).fetchall()

        if not rows:
            return f"Черга порожня 😉 {debug_tag}"

        msg_lines = [f"{r.uid_name}: {r.status}/{r.queue_state}" for r in rows]
        return "\n".join(msg_lines) + f"\n\n{debug_tag}"
    except Exception:
        logging.exception("Error in view_queue")
        return f"Помилка при отриманні черги ⚠️ {debug_tag}"
    finally:
        session.close()

async def join_queue(user_key: int):
    session = SessionLocal()
    debug_tag, debug_flag = get_debug_tag(user_key)
    try:
        row = session.execute(
            select(promo_queue)
            .where(promo_queue.c.user_key == user_key)
            .order_by(promo_queue.c.created_at.desc())
        ).first()

        if not row:
            new_uid = generate_uid_name()
            stmt = insert(promo_queue).values(
                user_key=user_key,
                uid_name=new_uid,
                status='on',
                queue_state='pending',
                debug_number=debug_flag
            )
            session.execute(stmt)
            session.commit()
            return f"Ви стали в чергу ✅{debug_tag}"

        last = row
        last_state = f"{last.status}/{last.queue_state}"

        if last.status == 'on' and last.queue_state == 'pending':
            return f"Ви вже в черзі ✅{debug_tag}"

        if last.status == 'off' and last.queue_state in ['pending', 'consumed']:
            stmt = update(promo_queue).where(promo_queue.c.id == last.id).values(
                status='off',
                queue_state='archive',
                uidprev_state=last_state,
                debug_number=debug_flag
            )
            session.execute(stmt)
            session.commit()

        new_uid = last.uid_name if last.uid_name else generate_uid_name()
        stmt = insert(promo_queue).values(
            user_key=user_key,
            uid_name=new_uid,
            status='on',
            queue_state='pending',
            debug_number=debug_flag
        )
        session.execute(stmt)
        session.commit()
        return f"Ви стали в чергу ✅{debug_tag}"

    except Exception:
        session.rollback()
        logging.exception("Error in join_queue")
        return f"Помилка при спробі стати в чергу ⚠️{debug_tag}"
    finally:
        session.close()


async def log_break(user_key: int):
    session = SessionLocal()
    debug_tag, debug_flag = get_debug_tag(user_key)
    try:
        row = session.execute(
            select(promo_queue)
            .where(promo_queue.c.user_key == user_key)
            .order_by(promo_queue.c.created_at.desc())
        ).first()

        if not row:
            return f"Спочатку станьте в чергу ⚠️{debug_tag}"

        last = row
        last_state = f"{last.status}/{last.queue_state}"

        if last.status == 'off' and last.queue_state == 'consumed':
            return f"Ви ще перекурюєте 📢{debug_tag}"

        stmt = update(promo_queue).where(promo_queue.c.id == last.id).values(
            status='off',
            queue_state='consumed',
            uidprev_state=last_state,
            debug_number=debug_flag
        )
        session.execute(stmt)
        session.commit()
        return f"Відмічено перекур 📢{debug_tag}"

    except Exception:
        session.rollback()
        logging.exception("Error in log_break")
        return f"Помилка при відмітці перекуру ⚠️{debug_tag}"
    finally:
        session.close()


async def leave_queue(user_key: int):
    session = SessionLocal()
    debug_tag, debug_flag = get_debug_tag(user_key)
    try:
        row = session.execute(
            select(promo_queue)
            .where(promo_queue.c.user_key == user_key)
            .order_by(promo_queue.c.created_at.desc())
        ).first()

        if not row:
            return f"Спочатку станьте в чергу ⚠️{debug_tag}"

        last = row
        last_state = f"{last.status}/{last.queue_state}"

        if last.status == 'on' and last.queue_state == 'pending':
            new_status = 'off'
            new_queue = 'pending'
        elif last.status == 'off' and last.queue_state in ['pending', 'consumed']:
            new_status = 'off'
            new_queue = 'archive'
        else:
            return f"Неможливо залишити чергу ⚠️{debug_tag}"

        stmt = update(promo_queue).where(promo_queue.c.id == last.id).values(
            status=new_status,
            queue_state=new_queue,
            uidprev_state=last_state,
            debug_number=debug_flag
        )
        session.execute(stmt)
        session.commit()

        if new_queue == 'archive':
            return f"Ви залишили чергу 🚫{debug_tag}"
        else:
            return f"Ви пропустили чергу 🚫{debug_tag}"

    except Exception:
        session.rollback()
        logging.exception("Error in leave_queue")
        return f"Помилка при виході з черги ⚠️{debug_tag}"
    finally:
        session.close()


# Buttons
def main_keyboard():
    kb = InlineKeyboardMarkup(row_width=2)
    kb.add(
        InlineKeyboardButton("👀 View Queue", callback_data="view_queue"),
        InlineKeyboardButton("➕ Join Queue", callback_data="join_queue"),
        InlineKeyboardButton("📢 Log Break", callback_data="log_break"),
        InlineKeyboardButton("🚫 Leave Queue", callback_data="leave_queue")
    )
    return kb


@dp.message_handler(commands=['start'])
async def start_cmd(message: types.Message):
    user_key = message.from_user.id
    uid_name = create_user_if_not_exists(user_key)
    await message.reply(
        f"Привіт! Я e-Perekur бот 👋\n\nВаш UID: {uid_name}\nОберіть дію:",
        reply_markup=main_keyboard()
    )


@dp.callback_query_handler(lambda c: c.data in ["view_queue", "join_queue", "log_break", "leave_queue"])
async def process_queue_actions(callback_query: types.CallbackQuery):
    action = callback_query.data
    user_key = callback_query.from_user.id

    logging.debug("Callback from user %s: %s", user_key, action)
    await callback_query.answer()
    
    if action == "view_queue":
        msg = await view_queue(user_key)
    elif action == "join_queue":
        msg = await join_queue(user_key)
    elif action == "log_break":
        msg = await log_break(user_key)
    elif action == "leave_queue":
        msg = await leave_queue(user_key)
    else:
        msg = "Невідома дія ⚠️"

    await bot.send_message(user_key, msg)


if __name__ == "__main__":
    logging.info("Bot started. Debug mode is %s", DEBUG)
    executor.start_polling(dp, skip_updates=True)
