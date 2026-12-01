Xbox Power Menu for Windows 11
A lightweight, controller-navigable Xbox One-style power overlay for Windows 11. Built as a single, zero-dependency hybrid Batch/PowerShell script, it lets you shut down, restart, sleep, or hibernate your PC directly from your couch using an Xbox controller.

<img width="530" height="508" alt="image" src="https://github.com/user-attachments/assets/4326cece-885a-4635-bc4a-48dce989ee66" />

Features

•	Console-Style Dark Overlay: Clean, full-screen dimmed UI inspired by the Xbox One power menu.

•	Native Controller Support: Reads XInput directly (xinput1_4.dll, xinput9_1_0.dll, or xinput1_3.dll)—no third-party controller mappers required to navigate the menu.

o	D-Pad Up/Down or Left Thumbstick: Navigate options

o	A Button: Confirm selection

o	B Button: Cancel and close menu

o	Full keyboard support (Up, Down, Enter, Esc) is also included.

•	Smart Power State Detection: Automatically queries powercfg /a on launch and only displays power modes (Sleep, Hibernate) that are actually supported and enabled on your PC.

•	Single-File Portable Script: Runs from a single .bat file with no external executables or installers needed.


• Quick Start
1.	Download XboxPowerMenu.bat and save it anywhere on your PC (e.g., C:\Scripts\XboxPowerMenu.bat).
2.	Double-click XboxPowerMenu.bat to test the menu.

Optional: Launch with the Xbox Guide Button
To make pressing the center Xbox button on your controller open the menu just like on a console:

Step 1: Disable the Default Game Bar Shortcut
1.	Open Windows Settings (Win + I) and go to Gaming > Game Bar.
2.	Turn Off Allow your controller to open Game Bar.

Step 2: Bind the Xbox Button (Choose One)
•	Using AutoHotkey v2 (Recommended):
1.	Install AutoHotkey v2.
2.	Create a script named XboxGuideListener.ahk with the following lines:

#Requires AutoHotkey v2.0
vk07::Run '"C:\Scripts\XboxPowerMenu.bat"', , "Hide"

3.	Press Win + R, run shell:startup, and drop the .ahk file inside so it runs automatically at login.


•	Using Steam:
1.	Add XboxPowerMenu.bat to Steam via Games > Add a Non-Steam Game to My Library.
2.	Open Steam > Settings > Controller > Guide Button Chord Layout and bind the Guide Button to launch the shortcut.
Requirements
•	Windows 10 or Windows 11
•	PowerShell 5.1+ (built into Windows)
•	Any XInput-compatible controller (Xbox One, Xbox Series X|S, Xbox 360)

