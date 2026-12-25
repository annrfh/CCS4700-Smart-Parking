#include <ESP32Servo.h>
#include <LiquidCrystal_I2C.h>

// ---- Pins (match with Luqman's wiring) ----
const int TRIG_A = 5,  ECHO_A = 18;
const int TRIG_B = 19, ECHO_B = 23;
const int PIN_IR = 27;       // pushbutton in Wokwi (LOW = vehicle)
const int PIN_SERVO = 13;
const int PIN_LED = 26;      // ON = spaces available
const int PIN_BUZZER = 25;

// ---- Settings ----
const int OCCUPIED_CM = 10;           // closer than this = slot occupied
const unsigned long CHECK_MS = 500;   // sensor read interval
const unsigned long OPEN_MS = 5000;   // barrier stays open this long
const int ANGLE_OPEN = 90, ANGLE_CLOSED = 0;

Servo barrier;
LiquidCrystal_I2C lcd(0x27, 16, 2);

bool slotA = false, slotB = false, barrierOpen = false;
unsigned long lastCheck = 0, openedAt = 0;
int lastFree = -1;

long readDistanceCm(int trig, int echo) {
  digitalWrite(trig, LOW);  delayMicroseconds(2);
  digitalWrite(trig, HIGH); delayMicroseconds(10);
  digitalWrite(trig, LOW);
  long us = pulseIn(echo, HIGH, 30000);   // timeout 30 ms
  if (us == 0) return 999;                // no echo = nothing close
  return us * 0.0343 / 2;
}

int freeSlots() { return (!slotA) + (!slotB); }

void updateLcd() {
  lcd.setCursor(0, 0);
  lcd.print("Free: "); lcd.print(freeSlots()); lcd.print("/2   ");
  lcd.setCursor(0, 1);
  lcd.print(barrierOpen ? "Barrier: OPEN  " : "Barrier: CLOSED");
}

void setBarrier(bool open) {
  barrierOpen = open;
  barrier.write(open ? ANGLE_OPEN : ANGLE_CLOSED);
  if (open) openedAt = millis();
  updateLcd();
}

void setup() {
  Serial.begin(115200);
  pinMode(TRIG_A, OUTPUT); pinMode(ECHO_A, INPUT);
  pinMode(TRIG_B, OUTPUT); pinMode(ECHO_B, INPUT);
  pinMode(PIN_IR, INPUT_PULLUP);
  pinMode(PIN_LED, OUTPUT);
  pinMode(PIN_BUZZER, OUTPUT);
  barrier.attach(PIN_SERVO);
  lcd.init(); lcd.backlight();
  setBarrier(false);
}

void loop() {
  unsigned long now = millis();

  // 1. Read slot sensors
  if (now - lastCheck >= CHECK_MS) {
    lastCheck = now;
    slotA = readDistanceCm(TRIG_A, ECHO_A) < OCCUPIED_CM;
    slotB = readDistanceCm(TRIG_B, ECHO_B) < OCCUPIED_CM;
    digitalWrite(PIN_LED, freeSlots() > 0);
    if (freeSlots() != lastFree) { lastFree = freeSlots(); updateLcd(); }
    Serial.printf("A:%d B:%d free:%d\n", slotA, slotB, freeSlots());
  }

  // 2. Vehicle at entrance
  bool vehicle = (digitalRead(PIN_IR) == LOW);
  if (vehicle && !barrierOpen) {
    if (freeSlots() > 0) setBarrier(true);
    else tone(PIN_BUZZER, 1000, 300);   // lot full: warning
  }

  // 3. Close barrier after delay, only if no vehicle in the way
  if (barrierOpen && !vehicle && now - openedAt >= OPEN_MS) setBarrier(false);
}
