#include <WiFiClient.h>
#include "SmartBoxClient.h"
WiFiClient espClient;
SmartLamp lamp(espClient);

#define LED_PIN 4      // GPIO4 = D2 sur NodeMCU
#define PWM_PIN 5      // Exemple : GPIO5 = D1
int currentBrightness = 0;
bool lampPower = false;

void setup() {
  Serial.begin(115200);
  
  pinMode(LED_PIN, OUTPUT);
  pinMode(PWM_PIN, OUTPUT);
  lamp.startConfigPortal();
  
  if (lamp.isWiFiConnected()) {
    lamp.connectMQTT("192.168.11.92", 1883, "boxin1", "123456");
    delay(2000);
    lamp.sendCapabilityValue(CAP_BRIGHTNESS, String(20));
    lamp.onCommand([](String command, String value) {
    Serial.println("🔨 Commande: " + command + " = " + value);
  
  value.toLowerCase();
  command.toLowerCase();
  
  if (command == "power") {
    lampPower = (value == "on" || value == "true" || value == "1");
    digitalWrite(LED_PIN, lampPower);
    lamp.sendCapabilityValue(CAP_ON_OFF, lampPower ? "on" : "off");
    Serial.println("💡 Lampe " + String(lampPower ? "ALLUMÉE" : "ÉTEINTE"));
    
  } else if (command == "brightness" && lampPower) {
    currentBrightness = value.toInt();
    currentBrightness = constrain(currentBrightness, 0, 100);
    
    int pwmValue = map(currentBrightness, 0, 100, 0, 1023);
    analogWrite(PWM_PIN, pwmValue);
    
    lamp.sendCapabilityValue(CAP_BRIGHTNESS, String(currentBrightness));
    Serial.println("🔆 Luminosité: " + String(currentBrightness) + "%");
  }
});
  }
}

void loop() {
  if (!lamp.isWiFiConnected()) {
    lamp.handleClient();
    return;
  }
  
  lamp.loop();
  delay(100);
}
