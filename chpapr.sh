#!/bin/bash

# COLORS
BLACK="\e[30m"
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
PURPLE="\e[35m"
CYAN="\e[36m"
WHITE="\e[37m"

# UTILITIES
RESET="\e[0m"
BOLD="\e[1m"
UNDERLINE="\e[4m"
ITALIC="\e[3m"

# Logs messages
INFO="[${BOLD}${BLUE}INFO${RESET}]"
NOTE="[${BOLD}${GREEN}NOTE${RESET}]"
ERROR="[${BOLD}${RED}ERROR${RESET}]"
ORDER="[${BOLD}${YELLOW}ORDER${RESET}]"
QUESTION="[${BOLD}${GREEN}QUESTION${RESET}]"

function help_panel() {
    echo -e "${ORDER} -- Help panel deployed. "
    echo ""
    echo -e "\t${NOTE} Your wallpapers MUST be in ~/Pictures/Wallpapers/"
    echo ""
    echo -e "\t${INFO} -c -> Change wallpaper"
    echo -e "\t${INFO} -l -> List wallpapers"
}

function list_wallpapers() {
    echo -e "${ORDER} -- Listing wallpapers. "
    for wallpaper in $(ls $HOME/Pictures/Wallpapers); do
	echo -e "\t${INFO} -- ${BOLD}${GREEN}${wallpaper}${RESET}"
    done
}

function search_monitors() {
    if [[ $(hyprctl monitors | grep -c Monitor) -ge 2 ]]; then
	echo -e "${ORDER} -- More than one monitor detected."
	for monitor in $(hyprctl monitors | grep Monitor | awk '{print $2}'); do
	    echo -e "\t${INFO} -- ${BOLD}${GREEN}${monitor}${RESET}"
	done
	return 0
    fi

    return 1
}

function verify_wallpaper() {
    local wallpaper="$1"

    if (ls $HOME/Pictures/Wallpapers/ | grep -xF ${wallpaper}) &>/dev/null; then
	return 0
    else
	return 1
    fi
}

function change_wallpaper() {
    function change_wallpaper_for_monitor() {
	local monitor="$1"
	local wallpaper="$2"

	line_to_change=$(cat $HOME/.config/hypr/hyprpaper.conf | grep -n "monitor = ${monitor}" -A 1 | tail -n 1 \
	    | awk '{print $1}' FS="-")

	sed -i "${line_to_change}c\    path = $HOME/Pictures/Wallpapers/${wallpaper}" "$HOME/.config/hypr/hyprpaper.conf"
    }

    if search_monitors; then
	for monitor in $(hyprctl monitors | grep Monitor | awk '{print $2}'); do
	    echo ""
	    read -p "=== Do you wanna modify wallpaper for this monitor? ${monitor} (y\n) -> " for_monitor

	    case "${for_monitor}" in
		y|Y)
		    echo ""
		    list_wallpapers
		    echo ""
		    read -p "=== Choose your wallpaper -> " wallpaper

		    if verify_wallpaper ${wallpaper}; then
			echo ""
			echo -e "${INFO} -- You wallpaper has been found"
			echo -e "${INFO} -- Changing it"

			change_wallpaper_for_monitor ${monitor} ${wallpaper}

			# Update hyprpaper
			(pkill hyprpaper) &>/dev/null
			(hyprpaper & disown) &>/dev/null

		    else
			echo -e "${ERROR} -- Your wallpaper was not found"
			exit 1
		    fi
		    ;;
		*)
		    ;;
	    esac

	done
    else
	list_wallpapers
	echo ""
	read -p "=== Choose your wallpaper -> " wallpaper

	if verify_wallpaper ${wallpaper}; then
	    monitor=$(hyprctl monitors | grep Monitor | awk '{print $2}')
	    change_wallpaper_for_monitor ${monitor} ${wallpaper}

	    # Update hyprpaper
	    (pkill hyprpaper) &>/dev/null
	    (hyprpaper & disown) &>/dev/null

	else
	    echo -e "${ERROR} -- Your wallpaper was not found"
	    exit 1
	fi
    fi
}

while [[ $# -gt 0 ]]; do
    clear
    option="$1"

    case "$1" in
	-h|--help|-help)
	    help_panel
	    ;;
	-l)
	    list_wallpapers
	    ;;
	-c)
	    change_wallpaper
	    ;;
	*)
	    help_panel

    esac

    shift
done

echo ""
