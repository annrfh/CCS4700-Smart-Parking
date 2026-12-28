# CCS4700-Smart-Parking
WOKWI LINK: https://wokwi.com/projects/484370417468476417

1. Confirmed wiring
Sensors and LCD
Component	Function	ESP32 GPIO
Ultrasonic 1	TRIG	5
Ultrasonic 1	ECHO	18
Ultrasonic 2	TRIG	17
Ultrasonic 2	ECHO	16
IR sensor	OUT	19
LCD	SDA	21
LCD	SCL	22

Servo motor
Servo wire	Connection
Brown	GND
Red	External 5V
Orange	GPIO 23

Buzzer
Buzzer pin	ESP32 connection
S	GPIO 25
+	VIN (5V)
-	GND

Bi-colour LEDs (additional connections)
LED	Colour	ESP32 GPIO
LED 1	Red	26
LED 1	Green	27
LED 2	Red	32
LED 2	Green	33
