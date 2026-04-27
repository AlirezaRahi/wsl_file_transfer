Here's a complete English README for your WSL file transfer script, similar in style to the previous one – with security notes, features, and your contact info.

---

# WSL File Transfer Tool

> **Effortless file transfer between Windows and WSL with progress visualization**  
> *Version 2.0 – For legitimate file management only*

![Bash](https://img.shields.io/badge/shell-bash-green?logo=gnu-bash)
![License](https://img.shields.io/badge/license-MIT-blue)
![Platform](https://img.shields.io/badge/platform-WSL%20%7C%20Windows-blue)

---

## 📖 Description

**WSL File Transfer Tool** is a user‑friendly Bash script that simplifies copying, moving, and synchronising files between your Windows environment and WSL (Windows Subsystem for Linux). It automatically converts paths (`C:\Users\...` ↔ `/mnt/c/Users/...`), shows a real‑time progress bar for large files, logs every operation, and even includes a search function and folder sync.

Whether you frequently move data between your Windows desktop and a Linux development environment or need to back up WSL files to Windows, this tool saves time and prevents path‑related mistakes.

> ⚠️ **IMPORTANT – INTENDED USE**  
> This tool is designed **only** for legitimate file operations on your **own** computer.  
> - Use it to manage personal or work files between Windows and WSL.  
> - Do **not** use it to copy, move, or delete files on systems you do not own or have explicit permission to access.  
> - The author assumes **no liability** for misuse or accidental data loss. Always keep backups of critical data.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Bidirectional transfers** | Windows → WSL and WSL → Windows |
| **Automatic path conversion** | Handles `C:\Folder\file.txt` ↔ `/mnt/c/Folder/file.txt` seamlessly |
| **Progress bar** | Shows percentage completion and transfer speed for large files (using `dd`) |
| **Full logging** | Every transfer is recorded with timestamp, source, destination, size and status |
| **Folder sync** | Synchronises entire directories with `rsync` (fallback to `cp`) |
| **File search** | Find files by name pattern inside Windows or WSL paths |
| **Transfer history** | View the last 20 transfers with success/failure indicators |
| **Move or copy** | Choose between copying or moving (deletes source after successful move) |
| **Error handling** | Checks existence of source, creates destination directories automatically |

---

## 📋 Requirements

- **WSL** (Windows Subsystem for Linux) with any distribution (Ubuntu, Debian, etc.)
- **Bash** 4.0+
- **Common utilities**: `sed`, `grep`, `dd`, `stat`, `mkdir`, `rm`, `cp`, `mv`, `find`
- **Optional but recommended**: `rsync` (for faster folder synchronisation)

Install optional dependencies (inside WSL):

```bash
sudo apt update && sudo apt install -y rsync
```

> No additional Windows software is required – the script uses `cmd.exe /c echo %USERNAME%` to detect your Windows username.

---

## 🚀 Installation

```bash
# Clone the repository (or just download the script)
git clone https://github.com/AlirezaRahi/wsl-file-transfer.git
cd wsl-file-transfer

# Make it executable
chmod +x wsl_file_transfer.sh

# Run it
./wsl_file_transfer.sh
```

If you prefer a single file without Git, simply save the script as `wsl_file_transfer.sh` and run the commands above.

---

## 🛠️ Usage

### Interactive Menu

Run the script without arguments to open the interactive menu:

```bash
./wsl_file_transfer.sh
```

You will see:

```
╔═══════════════════════════════════════════════╗
║     File Transfer between Windows & WSL v2.0  ║
╚═══════════════════════════════════════════════╝

✅ Windows ↔ WSL File Transfer Tool
════════════════════════════════════════
Windows user: YourName
Desktop path: /mnt/c/Users/YourName/Desktop
════════════════════════════════════════

Transfer options:
1) Transfer from Windows to WSL
2) Transfer from WSL to Windows
3) Sync two folders
4) Search for files
5) Show history
6) Settings
7) Exit
```

Simply enter the number and follow the prompts.

### Examples

#### Transfer a file from Windows Desktop to WSL home folder

```
Choice: 1
File path in Windows (e.g., C:\Users\file.txt): C:\Users\Alireza\Desktop\report.pdf
Destination path in WSL (e.g., /home/user/): /home/alireza/docs/
```

#### Transfer a file from WSL to Windows Downloads folder

```
Choice: 2
File path in WSL: /home/alireza/backup.tar.gz
Destination path in Windows: C:\Users\Alireza\Downloads\
```

#### Sync a WSL project folder to Windows backup

```
Choice: 3
Source path: /home/alireza/project
Destination path: D:\Backups\project
```

#### Search for all `.conf` files inside a Windows directory

```
Choice: 4
Search path: C:\ProgramData\SomeApp
Pattern: .conf
```

### Path Format Rules

| Environment | Example path | Converted internally to |
|-------------|--------------|--------------------------|
| Windows → WSL | `C:\Users\Name\file.txt` | `/mnt/c/Users/Name/file.txt` |
| WSL → Windows | `/mnt/c/Users/Name/file.txt` | `C:\Users\Name\file.txt` |
| WSL native | `/home/user/file.txt` | (unchanged) |
| Windows with D: | `D:\Data\file.iso` | `/mnt/d/Data/file.iso` |

The conversion happens automatically. You can type paths in either format – the script detects drive letters (`C:`, `D:`) and converts accordingly.

---

## 📁 Output & Logs

The script creates a log directory inside your WSL home:

```
~/transfer_logs/
└── transfers_YYYYMMDD.log
```

Each log line follows this format:

```
2025-04-28 15:30:22|C:\Users\Alireza\file.txt|/home/alireza/file.txt|2.45|success
```

To view the last 20 transfers, use option **5** in the menu. Logs can be cleared via **Settings → Clear logs**.

---

## ⚠️ Legal & Security Disclaimer

**Read carefully before using.**

- This software is provided **“AS IS”** without warranty of any kind.  
- It is intended **only** for managing files on your **personal** computer (Windows + WSL).  
- Do **not** use this tool to copy, move, or delete files on any remote system, shared drive, or computer you do not own without explicit permission.  
- The author (**Alireza Rahi**) is not responsible for data loss, corruption, or any damage caused by misuse of this script.  
- Always maintain **backups** of important data.  

By using this tool, you agree that you are solely responsible for the files you transfer.

---

## 🐞 Troubleshooting

| Problem | Solution |
|---------|----------|
| `cmd.exe /c echo %USERNAME%` fails | Your WSL might not have access to Windows executables. Edit the script and set `WIN_USER` manually. |
| `dd: unrecognized option 'status=progress'` | Old version of `dd` (e.g., on macOS). The script still works – progress bar will be simpler. |
| `rsync: command not found` | Install `rsync` with `sudo apt install rsync`. The script falls back to `cp -r`. |
| Permission denied when accessing `/mnt/c/...` | Ensure your Windows files are not open in another program. You may need to run WSL as administrator. |
| Transfer fails for very large files (>4GB) | `dd` with `bs=1M` works fine for any size. If the destination drive is FAT32, files >4GB are not supported. |

---

## 📜 License

This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.

---

## 📞 Contact

**Alireza Rahi**  
- 📧 Email: [alireza.rahi@outlook.com](mailto:alireza.rahi@outlook.com)  
- 💼 LinkedIn: [Alireza Rahi](https://www.linkedin.com/in/alireza-rahi-6938b4154/)  
- 💻 GitHub: [AlirezaRahi](https://github.com/AlirezaRahi)  
- 🎓 ORCID: [0009-0001-3466-170X](https://orcid.org/0009-0001-3466-170X)

Feel free to open issues or pull requests for improvements – but only for lawful enhancements.

---

**Happy (and safe) file management!** 💾