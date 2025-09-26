# 🔋 Battery Alert Bot

A lightweight **bash script** that monitors your system battery level and sends alerts when the charge is too low or too high.  
The bot can **notify**, **speak**, and even **vibrate** (if supported) to remind you to plug in or unplug your charger.  

---

## ✨ Features
- 🚨 Alerts when battery is **low**  
- ⚡ Alerts when battery is **high**  
- 🔔 Sends desktop notifications  
- 🗣️ Optional speech feedback  
- 📳 Optional vibration support  
- ⏳ Customizable check interval  

---

## 📦 Installation Guide

Here is a full step-by-step guide. Just copy the commands and run them in your terminal.

```bash
# 1. Clone this repository (download the project to your computer)
git clone https://github.com/your-username/battery-alert-bot.git

# 2. Go into the project folder
cd battery-alert-bot

# 3. Make the script executable (this gives you permission to run it)
chmod +x battery-alert.sh

# 4. Run the script directly from the folder
./battery-alert.sh

# 5. (Optional) Install it globally so you can run it from anywhere
sudo cp battery-alert.sh /usr/local/bin/battery-alert

# After installing globally, you can just run:
battery-alert

# 6. (Optional) Run the script in the background so it continues after closing the terminal
nohup ./battery-alert.sh &
