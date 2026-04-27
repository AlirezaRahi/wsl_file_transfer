#!/bin/bash
# filename: wsl_file_transfer.sh
# Exercise 5: File transfer between Windows and WSL with progress display

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Settings
HISTORY_FILE="$HOME/.transfer_history"
LOG_DIR="$HOME/transfer_logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/transfers_$(date +%Y%m%d).log"

# Get Windows username
WIN_USER=$(cmd.exe /c echo %USERNAME% 2>/dev/null | tr -d '\r')
if [ -z "$WIN_USER" ]; then
    WIN_USER="$USER"
fi

# Function to show banner
show_banner() {
    clear
    echo -e "${CYAN}╔═══════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║     File Transfer between Windows & WSL v2.0  ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function to log transfers
log_transfer() {
    local src=$1
    local dst=$2
    local size=$3
    local status=$4
    echo "$(date '+%Y-%m-%d %H:%M:%S')|$src|$dst|$size|$status" >> "$LOG_FILE"
}

# Function to convert paths
convert_path() {
    local path=$1
    local direction=$2  # "to_wsl" or "to_win"
    
    case $direction in
        "to_wsl")
            # Convert C:\path to /mnt/c/path
            echo "$path" | sed 's/\\/\//g' | sed 's/^C:/\/mnt\/c/' | sed 's/^D:/\/mnt\/d/'
            ;;
        "to_win")
            # Convert /mnt/c/path to C:\path
            echo "$path" | sed 's/^\/mnt\/c/C:/' | sed 's/\//\\/g'
            ;;
        *)
            echo "$path"
            ;;
    esac
}

# Function to show progress bar
show_progress() {
    local current=$1
    local total=$2
    local width=50
    local percent=$((current * 100 / total))
    local filled=$((percent * width / 100))
    
    printf "\r${CYAN}[${NC}"
    for ((i=0; i<filled; i++)); do printf "${GREEN}█${NC}"; done
    for ((i=filled; i<width; i++)); do printf "${WHITE}░${NC}"; done
    printf "${CYAN}]${NC} %3d%%" $percent
}

# Function to transfer file with progress display
transfer_file() {
    local src=$1
    local dst=$2
    local mode=$3  # "copy" or "move"
    
    # Convert paths
    if [[ "$src" =~ ^[A-Z]: ]]; then
        src_wsl=$(convert_path "$src" "to_wsl")
    else
        src_wsl="$src"
    fi
    
    if [[ "$dst" =~ ^[A-Z]: ]]; then
        dst_wsl=$(convert_path "$dst" "to_wsl")
    else
        dst_wsl="$dst"
    fi
    
    echo -e "\n${BLUE}📦 Source:${NC} $src"
    echo -e "${BLUE}📦 Destination:${NC} $dst"
    
    # Check if source file exists
    if [ ! -e "$src_wsl" ]; then
        echo -e "${RED}❌ Error: Source file does not exist${NC}"
        return 1
    fi
    
    # Create destination directory
    mkdir -p "$(dirname "$dst_wsl")"
    
    # Get file size
    if [ -f "$src_wsl" ]; then
        total_size=$(stat -c%s "$src_wsl" 2>/dev/null || stat -f%z "$src_wsl" 2>/dev/null)
        total_size_mb=$(echo "scale=2; $total_size / 1024 / 1024" | bc)
        
        echo -e "${YELLOW}📊 File size: $total_size_mb MB${NC}"
        
        # Transfer with progress display
        if [ "$mode" = "copy" ]; then
            echo -e "${CYAN}📋 Copying...${NC}"
            dd if="$src_wsl" of="$dst_wsl" bs=1M status=progress 2>&1 | grep -v records
        else
            echo -e "${CYAN}✂️ Moving...${NC}"
            dd if="$src_wsl" of="$dst_wsl" bs=1M status=progress 2>&1 | grep -v records
            if [ $? -eq 0 ]; then
                rm -f "$src_wsl"
            fi
        fi
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ Transfer completed successfully${NC}"
            log_transfer "$src" "$dst" "$total_size_mb" "success"
        else
            echo -e "${RED}❌ Transfer failed${NC}"
            log_transfer "$src" "$dst" "$total_size_mb" "failed"
        fi
    else
        # Transfer directory
        if [ "$mode" = "copy" ]; then
            cp -rv "$src_wsl" "$dst_wsl"
        else
            mv -v "$src_wsl" "$dst_wsl"
        fi
    fi
}

# Function to show history
show_history() {
    echo -e "\n${BLUE}📜 Transfer history:${NC}"
    echo "════════════════════════════════════════"
    
    if [ -f "$LOG_FILE" ]; then
        tail -20 "$LOG_FILE" | while IFS='|' read datetime src dst size status; do
            if [ "$status" = "success" ]; then
                echo -e "${GREEN}[✓]${NC} $datetime - $src -> $dst ($size MB)"
            else
                echo -e "${RED}[✗]${NC} $datetime - $src -> $dst"
            fi
        done
    else
        echo "  No transfers recorded yet"
    fi
}

# Function to sync two folders
sync_folders() {
    local src=$1
    local dst=$2
    
    echo -e "\n${BLUE}🔄 Syncing $src with $dst${NC}"
    
    # Convert paths
    src_wsl=$(convert_path "$src" "to_wsl")
    dst_wsl=$(convert_path "$dst" "to_wsl")
    
    if [ ! -d "$src_wsl" ]; then
        echo -e "${RED}❌ Error: Source folder does not exist${NC}"
        return
    fi
    
    mkdir -p "$dst_wsl"
    
    # Sync with rsync if available
    if command -v rsync &> /dev/null; then
        rsync -av --progress "$src_wsl/" "$dst_wsl/"
    else
        # otherwise use cp
        cp -rv "$src_wsl"/* "$dst_wsl"/ 2>/dev/null
    fi
    
    echo -e "${GREEN}✅ Sync complete${NC}"
}

# Function to search for files
search_files() {
    local path=$1
    local pattern=$2
    
    echo -e "\n${BLUE}🔍 Searching for '$pattern' in $path${NC}"
    
    path_wsl=$(convert_path "$path" "to_wsl")
    
    if [ ! -d "$path_wsl" ]; then
        echo -e "${RED}❌ Error: Path does not exist${NC}"
        return
    fi
    
    find "$path_wsl" -name "*$pattern*" 2>/dev/null | while read file; do
        size=$(du -h "$file" 2>/dev/null | cut -f1)
        if [ -d "$file" ]; then
            echo -e "${BLUE}[DIR]${NC} $file ($size)"
        else
            echo -e "${GREEN}[FILE]${NC} $file ($size)"
        fi
    done
}

# Function to show menu
show_menu() {
    echo -e "\n${YELLOW}Transfer options:${NC}"
    echo "1) Transfer from Windows to WSL"
    echo "2) Transfer from WSL to Windows"
    echo "3) Sync two folders"
    echo "4) Search for files"
    echo "5) Show history"
    echo "6) Settings"
    echo "7) Exit"
    
    read -p "Choice: " choice
    
    case $choice in
        1)
            read -p "File path in Windows (e.g., C:\Users\file.txt): " src
            read -p "Destination path in WSL (e.g., /home/user/): " dst
            transfer_file "$src" "$dst" "copy"
            ;;
        2)
            read -p "File path in WSL (e.g., /home/user/file.txt): " src
            read -p "Destination path in Windows (e.g., C:\Users\): " dst
            transfer_file "$src" "$dst" "copy"
            ;;
        3)
            read -p "Source path: " src
            read -p "Destination path: " dst
            sync_folders "$src" "$dst"
            ;;
        4)
            read -p "Search path: " path
            read -p "Pattern: " pattern
            search_files "$path" "$pattern"
            ;;
        5) show_history ;;
        6)
            echo -e "\n${CYAN}⚙️ Settings:${NC}"
            echo "1) Clear logs"
            echo "2) Show default paths"
            read -p "Choice: " set_choice
            case $set_choice in
                1) > "$LOG_FILE"; echo "Logs cleared" ;;
                2) 
                    echo "  Windows user: $WIN_USER"
                    echo "  Desktop: /mnt/c/Users/$WIN_USER/Desktop"
                    echo "  Documents: /mnt/c/Users/$WIN_USER/Documents"
                    ;;
            esac
            ;;
        7) exit 0 ;;
        *) echo -e "${RED}❌ Invalid option${NC}" ;;
    esac
}

# Main function
main() {
    show_banner
    
    echo -e "${GREEN}✅ Windows ↔ WSL File Transfer Tool${NC}"
    echo "════════════════════════════════════════"
    echo -e "Windows user: ${YELLOW}$WIN_USER${NC}"
    echo -e "Desktop path: ${BLUE}/mnt/c/Users/$WIN_USER/Desktop${NC}"
    echo "════════════════════════════════════════"
    
    while true; do
        show_menu
        read -p "Press Enter to continue..."
    done
}

# Run
main