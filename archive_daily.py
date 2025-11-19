from db import archive_daily
import logging
from dotenv import load_dotenv
from datetime import datetime

load_dotenv()
now = datetime.now()

if __name__ == "__main__":
    archive_daily()
    logging.debug(f"Archive done at {now}")
