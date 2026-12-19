#!/bin/bash

# Prevent direct execution
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    printf "Error: logger.sh is a module and must be sourced, not executed directly.\n" >&2
    printf "Usage: source helper.sh\n" >&2
    exit 1
fi

COLOR_RESET="\033[0m"
COLOR_MAIN="\033[1;96m"   # Bold Cyan
COLOR_TASK="\033[0;93m"   # Yellow
COLOR_VERIFY="\033[0;95m" # Magenta
COLOR_FINAL="\033[1;92m"  # Bold Green

center_boxed_text() {
    local text="$1"
    local width=60
    local inner_width=$((width - 2))

    # Construct horizontal border bar using pure Bash string substitution
    local blank_fill
    blank_fill=$(printf '%*s' "$inner_width" "")
    local border_bar="${blank_fill// /─}"

    # Print top border
    printf '┌%s┐\n' "$border_bar"

    # Print centered content lines inside the box
    while IFS= read -r line || [ -n "$line" ]; do
        local len=${#line}
        if [ "$len" -ge "$inner_width" ]; then
            printf '│%.*s│\n' "$inner_width" "$line"
        else
            local total_pad=$((inner_width - len))
            local left_pad=$((total_pad / 2))
            local right_pad=$((total_pad - left_pad))
            printf '│%*s%s%*s│\n' "$left_pad" "" "$line" "$right_pad" ""
        fi
    done <<< "$text"

    # Print bottom border
    printf '└%s┘\n' "$border_bar"
}

main_info() {
    local main_description="$1"
    echo -e "${COLOR_MAIN}"
    center_boxed_text "${main_description}"
    echo -e "${COLOR_RESET}"
}

pause_step() {
    local task_description="$1"
    echo -e "${COLOR_TASK}"
    echo -e "============================================================"
    echo -e " [TASK] ${task_description}"
    echo -e "============================================================${COLOR_RESET}"
    read -n 1 -s -r -p "Press any key to continue..."
    echo -e "${COLOR_TASK}"
    echo -e "------------------------------------------------------------"
    echo -e "${COLOR_RESET}"
}

verify_step() {
    local verify_description="$1"
    echo -e "${COLOR_VERIFY}"
    echo -e ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    echo -e ">>> Verification: ${verify_description}"
    echo -e "${COLOR_RESET}"
}

final_info() {
    local final_description="$1"
    echo -e "${COLOR_FINAL}"
    center_boxed_text "${final_description}"
    echo -e "${COLOR_RESET}"
}
