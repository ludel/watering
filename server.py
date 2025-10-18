import datetime
import os
import pathlib
import threading
import time
from collections import deque
from threading import Thread

import RPi.GPIO as gpio
import schedule
from bottle import route, run, template, redirect, request, abort

default_path = pathlib.Path(__file__).parent.resolve()
os.chdir(default_path)

# on passe en mode BMC qui veut dire que nous allons utiliser directement
# le numero GPIO plutot que la position physique sur la carte
gpio.setmode(gpio.BCM)

# defini le port GPIO 4 et 18 comme etant une sortie output
gpio.setup([4, 17, 27], gpio.OUT)

LOG_FILE = open('logs.csv', 'a')
CONFIG = {
    'logs': deque(maxlen=30),
    'watering': {'days': set(), 'time': None, 'is_on': False, 'duration': None},
    'lighting': {'days': set(), 'start': None, 'end': None, 'level': 10, 'increment': -1, 'is_on': False,
                 'duration': None, 'min_level': 1, 'max_level': 10, 'is_automatic': True}
}


def run_continuously(interval=1):
    cease_continuous_run = threading.Event()

    class ScheduleThread(threading.Thread):
        @classmethod
        def run(cls):
            while not cease_continuous_run.is_set():
                schedule.run_pending()
                time.sleep(interval)

    continuous_thread = ScheduleThread()
    continuous_thread.start()
    return cease_continuous_run


def write_log_file(line):
    print(*line, sep=',', end='\n', file=LOG_FILE, flush=True)


@route('/')
def index():
    return template('index', **CONFIG)


# ==========================================================
# ====================== Watering ==========================
# ==========================================================
def gpio_output_watering(remote_addr, status):
    mapping_status = {gpio.HIGH: 'ON', gpio.LOW: 'OFF'}
    now = datetime.datetime.now()
    gpio.output(17, status)

    line = (now, remote_addr, 'Watering', mapping_status[status])
    CONFIG['logs'].appendleft(line)
    write_log_file(line)


def start_watering(duration, remote_addr):
    gpio_output_watering(remote_addr, gpio.HIGH)
    CONFIG['watering']['is_on'] = True

    time.sleep(duration)

    gpio_output_watering(remote_addr, gpio.LOW)
    CONFIG['watering']['is_on'] = False


@route('/watering', method='POST')
def watering():
    duration = min(int(request.forms.duration), 30)
    start = Thread(target=start_watering, args=(duration, request.remote_addr))
    start.start()
    return redirect('/')


@route('/watering/schedule', method='POST')
def watering_schedule_set():
    schedule.clear('watering')

    try:
        datetime.datetime.strptime(request.forms.time, "%H:%M")
    except ValueError:
        return abort(400, 'invalid date format')

    CONFIG['watering']['time'] = request.forms.time
    CONFIG['watering']['days'] = set()
    CONFIG['watering']['duration'] = int(request.forms.duration)

    for day in ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'):
        callback = getattr(schedule.every(), day)
        if getattr(request.forms, day):
            CONFIG['watering']['days'].add(day)
            callback.at(request.forms.time).do(
                start_watering, duration=CONFIG['watering']['duration'], remote_addr=request.remote_addr
            ).tag('watering')
    return redirect('/')


@route('/watering/on')
def watering_on():
    gpio_output_watering(request.remote_addr, gpio.HIGH)
    CONFIG['watering']['is_on'] = True
    return redirect('/')


@route('/watering/off')
def watering_off():
    gpio_output_watering(request.remote_addr, gpio.LOW)
    CONFIG['watering']['is_on'] = False
    return redirect('/')


# ==========================================================
# ====================== Lighting ==========================
# ==========================================================

def gpio_output_lighting_switch(remote_addr, status):
    gpio.output(27, gpio.HIGH)
    time.sleep(0.3)
    gpio.output(27, gpio.LOW)

    line = (datetime.datetime.now(), remote_addr, 'Lighting', status)
    CONFIG['logs'].appendleft(line)
    write_log_file(line)


def start_lighting(remote_addr):
    if not CONFIG['lighting']['is_on']:
        gpio_output_lighting_switch(remote_addr, 'ON')
        CONFIG['lighting']['is_on'] = True


def end_lighting(remote_addr, mode='automatic'):
    if CONFIG['lighting']['is_on']:
        gpio_output_lighting_switch(remote_addr, 'OFF')
        CONFIG['lighting']['is_on'] = False


def start_lighting_duration(duration, remote_addr):
    start_lighting(remote_addr)
    time.sleep(duration * 60)
    end_lighting(remote_addr)


def set_level(level):
    while CONFIG['lighting']['level'] != level:
        gpio.output(4, gpio.HIGH)
        time.sleep(0.2)
        gpio.output(4, gpio.LOW)
        time.sleep(0.2)
        CONFIG['lighting']['level'] += CONFIG['lighting']['increment']

        if CONFIG['lighting']['level'] == 10:
            CONFIG['lighting']['increment'] = -1
        elif CONFIG['lighting']['level'] == 1:
            CONFIG['lighting']['increment'] = 1


def adjust_light_level():
    lighting = CONFIG['lighting']
    if not lighting['is_on'] or not lighting['start'] or not lighting['end'] or not lighting['is_automatic']:
        return

    start = datetime.datetime.combine(
        datetime.date.today(), datetime.datetime.strptime(lighting['start'], '%H:%M').time()
    )

    end = datetime.datetime.combine(
        datetime.date.today(), datetime.datetime.strptime(lighting['end'], '%H:%M').time()
    )
    delta_time = (end - start).total_seconds()
    half_duration = delta_time / 2
    current_time = datetime.datetime.now()
    elapsed_time = (current_time - start).total_seconds()
    if elapsed_time <= half_duration:
        # Phase d'augmentation de la luminosité
        brightness = lighting['min_level'] + (lighting['max_level'] - lighting['min_level']) * (
                elapsed_time / half_duration)
    else:
        # Phase de diminution de la luminosité
        brightness = lighting['max_level'] - (lighting['max_level'] - lighting['min_level']) * (
                (elapsed_time - half_duration) / half_duration)
    brightness = int(brightness)
    if lighting['level'] != brightness:
        set_level(brightness)
        line = (datetime.datetime.now(), 'auto', 'Lighting', f'level {brightness}')
        write_log_file(line)


schedule.every(1).minutes.do(adjust_light_level)


@route('/lighting', method='POST')
def lighting_duration():
    CONFIG['lighting']['duration'] = int(request.forms.duration)
    start = Thread(target=start_lighting_duration, args=(CONFIG['lighting']['duration'], request.remote_addr))
    start.start()
    CONFIG['lighting']['is_automatic'] = False
    return redirect('/')


@route('/lighting/schedule', method='POST')
def lighting_schedule_set():
    schedule.clear('lighting')
    CONFIG['lighting']['start'] = request.forms.start
    CONFIG['lighting']['end'] = request.forms.end
    CONFIG['lighting']['days'] = set()

    for day in ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'):
        callback_start = getattr(schedule.every(), day)
        callback_end = getattr(schedule.every(), day)
        if getattr(request.forms, day):
            CONFIG['lighting']['days'].add(day)
            callback_start.at(request.forms.start).do(start_lighting, remote_addr=request.remote_addr).tag('lighting')
            callback_end.at(request.forms.end).do(end_lighting, remote_addr=request.remote_addr).tag('lighting')

    return redirect('/')


@route('/lighting/level', method='POST')
def lighting_level():
    level = int(request.forms.level)
    set_level(level)
    line = (datetime.datetime.now(), request.remote_addr, 'Lighting', f'level {level}')
    write_log_file(line)
    CONFIG['lighting']['is_automatic'] = False
    return redirect('/')


@route('/lighting/on')
def lighting_on():
    start_lighting(request.remote_addr)
    CONFIG['lighting']['is_automatic'] = False
    return redirect('/')


@route('/lighting/off')
def lighting_off():
    end_lighting(request.remote_addr)
    CONFIG['lighting']['is_automatic'] = True
    return redirect('/')


@route('/lighting/set-min-max', method='POST')
def lighting_set_min_max():
    CONFIG['lighting']['max_level'] = int(request.forms.max)
    CONFIG['lighting']['min_level'] = int(request.forms.min)
    return redirect('/')


if __name__ == '__main__':
    stop_run_continuously = run_continuously()
    run(host='192.168.1.63', port=1806, debug=False)

    gpio.output(17, gpio.LOW)
    gpio.output(4, gpio.LOW)
    gpio.cleanup()

    stop_run_continuously.set()
    LOG_FILE.close()
    print("Stop")
