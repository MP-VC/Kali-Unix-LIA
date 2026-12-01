 GNU nano 9.3                                                                                                                                                                                                                                                                                                     autocheckpoint.sh                                                                                                                                                                                                                                                                                                              
#!/bin/bash

user=$(whoami)
userPath=/home/$user

getDate() {
        date +%Y-%m-%d_%H-%M-%S
}

createNewCheckpoint() {
        local oldVersionPath=/home/$user/oldcheckpoints/$(getDate)

        if [ -d "$userPath/checkpoint"  ]; then
                if [ ! -d "$userPath/oldcheckpoints" ]; then
                        mkdir -p $userPath/oldcheckpoints
                fi
                cp -al $userPath/checkpoint $oldVersionPath
        fi

        rsync -ah --info=progress2 --delete --exclude=/oldcheckpoints --exclude=/checkpoint "$userPath/" "$userPath/checkpoint"
}

viewOldCheckpoints() {
        if [ -d oldcheckpoints ]; then
                ls -1 $userPath/oldcheckpoints/
        else
                echo "This folder does not exist yet."
        fi
}

clearOldCheckpoint() {
        read -rp "Are you sure? y/n: " choice
        if [ "$choice" = "y" ]; then
                if [ -d "$userPath/oldcheckpoints" ]; then
                        chmod -R u+wx $userPath/oldcheckpoints 2> /dev/null
                        rm -rf $userPath/oldcheckpoints 2> /dev/null
                else
                        echo "This folder does not exist yet."
                fi
        elif [ "$choice" = "n" ]; then
                echo "Returning."
                return
        else
                echo "Invalid option."
                clearOldCheckpoint
        fi
}

restoreOldCheckpoint() {
        if [ ! -d "$userPath/oldcheckpoints" ]; then
                echo "No old checkpoints available."
                return
        fi

        echo "Available checkpoints:"
        ls -1 "$userPath/oldcheckpoints"

        read -rp "Enter the checkpoint name to restore: " checkpoint

        local selectedPath="$userPath/oldcheckpoints/$checkpoint"

        if [ ! -d "$selectedPath" ]; then
                echo "Checkpoint does not exist."
                return
        fi

        echo ""
        echo "WARNING: This will revert your home directory."
        echo "Files created after this checkpoint may be deleted."
        read -rp "Are you sure you want to continue? y/n: " choice

        if [ "$choice" = "n" ]; then
                echo "Restore cancelled."
                return
        elif [ "$choice" = "y" ]; then
                createNewCheckpoint
                rsync -aH --delete --exclude='/oldcheckpoints' --exclude='/checkpoint' "$selectedPath/" "$userPath/"
        fi
}

menu() {
        cd
        clear

        echo "===================================="
        echo "          CHECKPOINT SYSTEM"
        echo "===================================="

        echo "1. Create new checkpoint"
        echo "2. View old checkpoints"
        echo "3. Clear old checkpoints"
        echo "4. Restore old checkpoint"
        echo "0. Exit"

        read -rp "select an option: " choice

        case "$choice" in
                1) createNewCheckpoint ;;
                2) viewOldCheckpoints ;;
                3) clearOldCheckpoint ;;
                4) restoreOldCheckpoint ;;
                0) exit 0 ;;
                *) echo "Invalid option." ;;
        esac

        read -rp "Press Enter to return..."
}

while true
do
        menu
done


