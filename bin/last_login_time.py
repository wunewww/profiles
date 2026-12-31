#!/usr/bin/python3
# last_login_time.py
# Used by ~/.zlogin
# Show the last login info from `last`

import subprocess
import datetime
import json
from zoneinfo import ZoneInfo

LAST_EXEC = [ "last", "--libxo", "json"]
ORIG_DATE_FORMAT = "%Y %a %b %d %H:%M"
# BEGIN_TIME_FORMAT = "%a %b %d %H:%M:%S CAT %Y"
OUTPUT_DATE_FORMAT = "%Y-%m-%d, %H:%M"

def get_last():
    result = subprocess.run( LAST_EXEC, capture_output=True, check=True )
    result_json = json.loads(result.stdout)
    return result_json

def get_date(last_login_event):
    now = datetime.datetime.now(ZoneInfo("Africa/Lusaka"))

    event_time = datetime.datetime.strptime(
        f"{now.year} {last_login_event['login-time']}",
        ORIG_DATE_FORMAT
    ).replace(tzinfo=now.tzinfo)

    if event_time > now:
        event_time = event_time.replace(year=now.year - 1)

    return event_time

if __name__ == "__main__":
    login_log = get_last()["last-information"]

    last_login = login_log["last"][1]

    last_login_time = get_date(last_login)

    alert_text = ( f"Last login: {last_login_time.strftime(OUTPUT_DATE_FORMAT)} by {last_login['user']} from {last_login['from']} on {last_login['tty']}"
                   if last_login['from']
                   else f"Last login: {last_login_time.strftime(OUTPUT_DATE_FORMAT)} by {last_login['user']} on {last_login['tty']}"
                  )

    print(alert_text)
