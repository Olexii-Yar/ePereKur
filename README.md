# Script for App with Simple Usage (Test Version)

## Architecture  
The application **“e-Perekur”** implements a Telegram bot based on a single-table logic that monitors users’ requests to share space.  
All records are anonymous, and the app uses a very lightweight friendly architecture.  
The program core currently works without notifications; these may be added in future functionality upgrades.

## Database Structure  

```mysql
CREATE TABLE promo_queue (
  id INT AUTO_INCREMENT PRIMARY KEY,                -- Unique record ID
  message_type VARCHAR(10) NOT NULL DEFAULT 'text', -- Message type: text, photo, video…
  text TEXT,                                        -- Message text or caption
  media_url TEXT,                                   -- URL or path to media
  status ENUM('on','off','archive') NOT NULL DEFAULT 'on',  -- Current state: on / off / archive
  uid_name VARCHAR(50) NOT NULL DEFAULT '',         -- Record owner (e.g. NICK_NN+RANDOM)
  user_key BIGINT,                                  -- Additional user key, can be linked to users table
  queue_state ENUM('pending','active','consumed') DEFAULT 'pending', -- State in the queue
  debug_number VARCHAR(50),                         -- Debug identifier
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,   -- Date and time of creation
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Auto-updated timestamp
  space_queue_id BIGINT,                            -- FK to spaces_in_queue (or spaces)
  uidprev_state TEXT                                -- Show the short day history cache with last state
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Recommended indexes for faster lookups:
-- 1. Find latest active record per user by status
CREATE INDEX idx_user_status
ON promo_queue (user_key, status, created_at DESC);

-- 2. Find latest record per user by queue_state
CREATE INDEX idx_user_queue_state
ON promo_queue (user_key, queue_state, created_at DESC);
```

:one: **Таблиця станів для promo_queue=**
| Поточний стан | Дія користувача | Новий стан / рядок | Примітка |
|---------------|-----------------|-------------------|-----------|
| —             | Join Queue      | `on/pending`      | Якщо старий рядок був `off/consumed` або `off/pending` → архівуємо старий (`off/archive`) і створюємо новий |
| `on/pending`  | Leave Queue     | `off/pending`     | Користувач пропустив чергу до перекуру |
| `on/pending`  | Log Break       | `off/consumed`    | Тимчасово пішов на перекур |
| `off/pending` | Leave Queue     | `off/archive`     | Повторно залишив чергу для перекуру |
| `off/pending` | Log Break       | `off/consumed`    | Пішов на перекур, хоча ще не був активним |
| `off/consumed`| Leave Queue     | `off/archive`     | Залишив чергу після перекуру |
| `off/pending` | (нічого / час)  | `off/archive`     | Автоматичне архівування кожного дня о "05:30" |
| —             | —               | —                 | **Нижче повторні дії** |
| `off/consumed`| Join Queue      | `on/pending`      | Старий рядок → `off/archive`, новий рядок створюється |
| —             | Log Break       | —                 | Виводить меседж станьте в чергу |
| —             | Leave Queue     | —                 | Виводить меседж станьте в чергу |
| `off/consumed`| Log Break       | `off/consumed`    | Виводить меседж ви ще курите |
| `on/pending`  | Join Queue      | `on/pending`      | Виводить меседж ви вже в черзі |
| `off/pending` | Join Queue      | `on/pending`      | Старий рядок → `off/archive`, новий рядок створюється |

✅ Пояснення:

- promo_queue завжди містить останній стан рядка для користувача
- Коли відбувається повторний Join → старий рядок архівується, новий створюється
- Ця таблиця покриває усі сценарії кнопок: View Queue, Join Queue, Log Break, Leave Queue
- Ми «щодня переводимо все в off/archive» та попередній стан відмічаєм в uidprev_state


:two: Логіка кнопок View Queue, Join Queue, Log Break, Leave Queue «short overview»=

View Queue: показує on/pending, off/consumed, off/pending (архів не показує).
Join Queue: завжди створює on/pending, при потребі архівує старий рядок.
Log Break: переводить поточний рядок у off/consumed.
Leave Queue: переводить у off/pending або off/archive залежно від контексту.


:three: Опис відображення черги за кніпкой View Queue=

Показує рядки за спаданням статусів / по даті створення:

- on/pending → ті, хто стоять в черзі
- off/consumed → ті, хто зараз на перекурі
- off/pending → ті, хто стояли, і не закрили чергу
- off/archive → не показує

## Hosting setup of .py script

Активація кроном щоденого самоочищення=
```
30 7 * * * /home/tabex/virtualenv/eperekur/3.8/bin/python /home/tabex/eperekur/archive_daily.py >> /home/tabex/eperekur/archive.log 2>&1
```

Enter to the virtual environment, run the command:
```
source /home/tabex/virtualenv/eperekur/3.8/bin/activate 
```

Для першого запуску=
```
cd /home/tabex/eperekur
screen -S eperekur_bot
python main.py
```

Потім Ctrl+A → D для від’єднання, бот продовжує працювати.
Щоб повернутися=

```
screen -ls
screen -r eperekur_bot
```

## e-Perekur Bot Logic

This chatbot contains predefined messages (welcome, subscribe, unsubscribe, etc.) configured in main.py.
It also provides functional buttons for users to interact with:

✅ View Queue

➕ Join Queue

📢 Log Break

🚫 Leave Queue


## For future normalization ER-diagram

spaces (1) ───< spaces_in_queue >─── promo_queue (1) ─── users
      │
      └──< events >──< events_in_queue >── promo_queue
	  
**Notes:** TBD*

spaces - a reference table of available locations.

spaces_in_queue - intermediate table linking spaces to queue records.

promo_queue - main queue table storing user entries and their states.

users - optional future table for storing detailed user info.

events - space-related events (can affect multiple queue records).

events_in_queue - intermediate table mapping events to specific promo_queue entries.

==
*This allows you to track repeated actions, such as canceling or updating the queue, 
and saves analytics for more details in the advanced version.