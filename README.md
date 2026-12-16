# Acer CLEVO RGB Controller

A custom Windows GUI for controlling RGB keyboard lighting on compatible CLEVO-based laptops.

**Developed by Abhinav S. Nair**

Tested and working on the **Acer ALG AL15G-53** (Keyboard Model ID: `0xA554`).

## Features

- Simple graphical interface for keyboard lighting control.
- Multiple keyboard animation effects.
- Adjustable animation speed.
- Switch between effects through the GUI.
- Background execution using a Windows service.
- Designed to keep the selected lighting effect running after closing the GUI.


## Compatibility

| Device | Status |
|---|---|
| Acer ALG AL15G-53 | Tested and working |
| Other CLEVO-based laptops | Not yet tested; compatibility may vary |

**Note:** Compatibility depends on the keyboard controller and supported hardware interface. This project is not guaranteed to work on every CLEVO-based laptop.

## Requirements

- Windows 10 or Windows 11.
- A compatible CLEVO-based keyboard controller.
- CppKeyboardColour utility by DeviceIoControl.
- Administrator privileges for service management.

## Installation and Usage

1. Download or clone this repository.
2. Obtain the required CppKeyboardColour utility from its original repository.
3. Follow the setup instructions provided with the project.
4. Run the controller with administrator privileges.
5. Select a lighting effect and adjust its speed.
6. Click **Apply** to activate the selected effect.

*Detailed installation instructions will be added as the project is finalized.*

## Technologies Used

- PowerShell
- Windows Forms
- Windows Services
- CppKeyboardColour utility

## Credits and Acknowledgements

This project uses **CppKeyboardColour**, developed by **DeviceIoControl**, as its underlying keyboard-control utility.

Original repository:  
https://github.com/DeviceIoControl/CppKeyboardColour

Special thanks to DeviceIoControl for developing the utility that made this project possible.

The GUI and its Windows background-management workflow were developed by **Abhinav S. Nair**.


## Prerequisites

**CppKeyboardColour is REQUIRED for this application to work.**

This application uses the CppKeyboardColour utility developed by DeviceIoControl to communicate with compatible CLEVO keyboard controllers.

Before running Acer CLEVO RGB Controller:

1. Download CppKeyboardColour from its original repository:
   https://github.com/DeviceIoControl/CppKeyboardColour
2. Follow its installation/setup instructions.
3. Make sure the required `CLEVO_KeyboardColour.exe` utility is available at the expected location:
   `C:\ClevoKB\Service\CLEVO_KeyboardColour.exe`
4. Run Acer CLEVO RGB Controller with administrator privileges.

**Without the required CppKeyboardColour utility installed and configured, this application will not work.**

Refer to the original repository for its documentation and licence.

Please refer to the original repository for its licence and usage conditions. The original utility is a separate project and is not owned by this repository.

## Disclaimer


> [!WARNING]
> **KNOWN ISSUE: SWITCHING BETWEEN LIGHTING EFFECTS MAY CAUSE THE APPLICATION TO CRASH.**
>
> The current version has an issue with stopping an already-running lighting effect before starting another one. This can cause the application to crash when switching effects.
>
> This issue is currently under investigation. Please be aware of this limitation when using the application.

This is an independent community project. It is not officially affiliated with, endorsed by, or supported by Acer or CLEVO.

Use at your own risk. Compatibility and functionality may vary depending on the laptop model and keyboard controller.

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.

