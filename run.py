import time

import RPi.GPIO as gpio

# on passe en mode BMC qui veut dire que nous allons utiliser directement
# le numero GPIO plutot que la position physique sur la carte
gpio.setmode(gpio.BCM)

# defini le port GPIO 4 et 18 comme etant une sortie output
gpio.setup([4, 17, 27], gpio.OUT)

gpio.output(17, gpio.HIGH)

time.sleep(1)

gpio.output(17, gpio.HIGH)
gpio.cleanup()

# 4 level
# 27 light
# 17 watering