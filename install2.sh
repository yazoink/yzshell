#!/usr/bin/env bash

# todo:
# - silence echo to file outputs
# - general clean-up

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
TARGET_DIR=~/.local/share/yzshell
BIN_DIR=$TARGET_DIR/bin
SYS_ENV_FILE=/etc/environment
ENV_FILE=$TARGET_DIR/env
ZEN_PROFILE="yzshell"

COL_HLIGHT_1=$'\e[1;34m' # blue, bold
COL_HLIGHT_2=$'\e[1;32m' # green, bold
#COL_HLIGHT_3=$'\e[1;33m' # yellow, bold
COL_HEADINGS=$'\e[1;31m'
COL_PARENS=$'\e[0;33m'
COL_ERR=$'\e[1;31m' # red, bold
COL_RESET=$'\033[0m'

PROMPT_START="${COL_HLIGHT_2}::${COL_RESET}"
PROMPT_END="${COL_HLIGHT_1}>>${COL_RESET}"

function main() {
    declare -A global_env_vars
    deps=("networkmanager" "gum" "adw-gtk-theme" "alsa-utils" "bc" "blueman" "bluez" "bluez-utils" "brightnessctl" "cmake" "cpio" "curl" "dconf" "direnv" "eza" "ffmpegthumbnailer" "file-roller" "freetype2" "fzf" "gcc" "gnome-keyring" "grim" "gsettings-desktop-schemas" "gvfs" "gvfs-gphoto2" "gvfs-mtp" "gvfs-smb" "htop" "jq" "kvantum" "kvantum-qt5" "libgsf" "libnotify" "lm_sensors" "mako" "man-db" "mate-polkit" "meson" "mpc" "mpd" "ncmpcpp" "network-manager-applet" "ntfsprogs" "nvim" "otf-font-awesome" "papirus-icon-theme" "pbzip2" "pigz" "pkgconf" "playerctl" "polkit" "poppler-glib" "psmisc" "python-gobject" "python-pillow" "python-requests" "python-yaml" "p7zip" "qt5-wayland" "qt5ct" "qt6-wayland" "qt6ct" "slurp" "stow" "swaybg" "swayosd" "tex-gyre-fonts" "ttf-nerd-fonts-symbols" "tumbler" "udiskie" "udisks2" "vim" "waybar" "wdisplays" "webp-pixbuf-loader" "wget" "wlr-randr" "wl-clipboard" "wofi" "xdg-desktop-portal-gtk" "xdg-desktop-portal-wlr" "xdg-utils" "xorg-xwayland" "xz" "yazi" "neovim" "python-isort" "python-black" "prettier" "shfmt" "yamllint" "yamlfmt" "uncrustify" "typstyle" "stylua" "greetd" "noto-fonts-emoji" "noto-fonts-extra" "wf-recorder" "thunar" "thunar-archive-plugin" "thunar-media-tags-plugin" "thunar-shares-plugin" "alacritty" "pipewire" "wireplumber" "pipewire-pulse" "pipewire-alsa" "pipewire-jack" "alsa-utils")
    aur_deps=("python-chevron" "eww-git" "papirus-folders" "poweralertd" "ttf-gabarito-git" "ttf-aporetic" "breezex-cursor-theme" "wayland-pipewire-idle-inhibit" "vesktop-bin" "ttf-twemoji-color" "ananicy-cpp" "irqbalance" "memavaild" "nohang" "preload" "prelockd" "uresourced" "hyprland-git" "hypridle-git" "hyprlock-git" "hyprpicker-git" "hyprqt6engine-git" "xdg-desktop-portal-hyprland-git" "hyprwayland-scanner-git" "hyprtoolkit-lua-git" "hyprland-protocols-git" "zen-browser-bin")
    opt_deps=(
        "android-tools"
        "cryptsetup"
        "fastfetch"
        "galculator"
        "gimp"
        "keepassxc"
        "kruler"
        "libreoffice-still"
        "nicotine+"
        "pluma"
        "prismlauncher"
        "qbittorrent"
        "tree"
        "yt-dlp"
        "code"
    )
    vscode_exts=(
        "pkief.material-icon-theme "
        "pkief.material-product-icons"
    )
    declare -A opt_vscode_exts=(
        ["meta.pyrefly"]=true
        ["ms-python.python"]=true
        ["pinage404.bash-extension-pack"]=true
        ["eww-yuck.yuck"]=true
        ["devsense.phptools-vscode"]=true
        ["redhat.vscode-yaml"]=true
        ["redhat.vscode-xml"]=true
        ["ecmel.vscode-html-css"]=true
        ["yzhang.markdown-all-in-one"]=true
        ["tamasfe.even-better-toml"]=true
        ["sumneko.lua"]=true
        ["imgildev.vscode-mustache-snippets"]=true
    )
    declare -A zen_exts=(
        ["uBlock Origin"]="uBlock0@raymondhill.net"
        ["SponsorBlock"]="sponsorBlocker@ajay.app"
        ["Stylus"]="{7a7a4a92-a2a0-41d1-9fd7-1e92480d612d}"
        ["Violentmonkey"]="{aecec67f-0d10-4fa7-b7c7-609a2db280cf}"
        ["LocalCDN"]="{b86e4813-687a-43e6-ab65-0bde4ab75758}"
        ["ClearURLs"]="{74145f27-f039-47ce-a470-a662b129930a}"
        ["Floccus"]="floccus@handmadeideas.org"
        ["Control Panel for Twitter"]="{5cce4ab5-3d47-41b9-af5e-8203eea05245}"
        ["Control Panel for YouTube"]="control-panel-for-youtube@jbscript.dev"
        ["KeePassXC-Browser"]="keepassxc-browser@keepassxc.org"
        ["I Still Don't Care About Cookies"]="idcac-pub@guus.ninja"
        ["enhanced-h264ify"]="{9a41dee2-b924-4161-a971-7fb35c053a4a}"
        ["SleepyTabs"]="sleepytabs@spicykatsu.dev"
        ["LibRedirect"]="7esoorv3@alefvanoon.anonaddy.me"
    )
    declare -A zen_exts_enabled
    essential_deps=(coreutils python git wget)
    services_disable=(
        "systemd-oomd.socket" 
        "systemd-oomd" 
        "systemd-networkd" 
        "systemd-resolved"
        "iwd"
        "dhcpcd"
        "netctl"
    )
    services_enable=(
        "NetworkManager"
        "greetd"
        "ananicy-cpp"
        "irqbalance"
        "memavaild"
        "nohang"
        "preload"
        "prelockd"
        "uresourced"
        "fstrim.timer"
        "swayosd-libinput-backend.service"
        "bluetooth.service"
    )
    services_enable_user=("mpd")
    dirs=(
        "assets"
        "colourschemes"
        "dotfiles"
        "templates"
        "misc"
        "scripts"
        "lib"
        "install"
    )
    exes=(
        "yzshell"
        "yzconf"
        "yzwallpaper"
        "yzwidgets"
        "yzpicker"
        "yzrecorder"
        "yzshot"
        "yzctl"
        "yzbinds"
        "base16-to-yzshell-scheme"
        "base16-to-yzshell-template"
    )

    install_deps=true
    install_opt_deps=false
    skip_configuration=false # skip configuring gpu drivers, vscode, etc.

    for arg in "$@"; do
        case "${arg}" in
            "-sd" | "--skip-deps")
                install_deps=false
                ;;
            "-sc" | "--skip-configuration")
                skip_configuration=true
                ;;
            "-o" | "--optional-deps")
                install_opt_deps=true
                ;;
        esac
    done

    echo ""
    #heading_1 "yzshell installation"

    if ! $skip_configuration; then # configuration
        heading_1 "Configuration"
        heading_2 "Select GPU drivers"
        opts=(
            "Intel"
            "Intel legacy $(parenthesis "gen 2-7")"
            "AMD"
            "None"
        )
        print_numbered_list "${opts[@]}"
        choose $?
        case $? in
            1) # intel
                deps+=(
                    "mesa"
                    "vulkan-intel"
                    "intel-media-driver"
                    "vpl-gpu-rt"
                )
                global_env_vars[LIBVA_DRIVER_NAME]="iHD"
                global_env_vars[VDPAU_DRIVER]="va_gl"
                ;;
            2) # intel legacy
                deps+=(
                    "mesa-amber"
                    "libva-intel-driver"
                    "intel-media-sdk"
                )
                global_env_vars[LIBVA_DRIVER_NAME]="i965"
                global_env_vars[VDPAU_DRIVER]="va_gl"
                ;;
            3) # amd
                deps+=(
                    "mesa"
                    "libva-mesa-driver"
                    "vulkan-radeon"
                    "libvdpau-va-gl"
                )
                global_env_vars[LIBVA_DRIVER_NAME]="radeonsi"
                global_env_vars[VDPAU_DRIVER]="va_gl"
                ;;
            *) ;;
        esac

        for key in "${!zen_exts[@]}"; do # zen exts
            zen_exts_enabled[$key]=true
        done
        zen_exts_enabled["enhanced-h264ify"]=false

        while true; do
            opts=()
            for key in "${!zen_exts_enabled[@]}"; do
                s="${key}"
                if ${zen_exts_enabled[$key]}; then
                    s+=" $(parenthesis "selected")"
                fi
                opts+=("${s}")
            done
            opts+=("${COL_HLIGHT_1}Confirm${COL_RESET}")

            echo ""
            heading_2 "Zen browser extensions"
            echo -e "Select to toggle installation status\n"
            print_numbered_list "${opts[@]}"
            choose $?
            result=$?

            [[ $result -eq ${#opts[@]} ]] && break

            i=1
            for key in "${!zen_exts_enabled[@]}"; do
                if [[ $i -eq $result ]]; then
                    if ${zen_exts_enabled[$key]}; then
                        zen_exts_enabled[$key]=false
                    else
                        zen_exts_enabled[$key]=true
                    fi
                    break
                fi
                ((i += 1))
            done
        done
        if $install_opt_deps; then
            while true; do # vscode exts
                opts=()
                for key in "${!opt_vscode_exts[@]}"; do
                    s="${key}"
                    if ${opt_vscode_exts[$key]}; then
                        s+=" $(parenthesis "selected")"
                    fi
                    opts+=("${s}")
                done
                opts+=("${COL_HLIGHT_1}Confirm${COL_RESET}")

                echo ""
                heading_2 "VsCodium extensions"
                echo -e "Select to toggle installation status\n"
                print_numbered_list "${opts[@]}"
                choose $?
                result=$?

                [[ $result -eq ${#opts[@]} ]] && break

                i=1
                for key in "${!opt_vscode_exts[@]}"; do
                    if [[ $i -eq $result ]]; then
                        if ${opt_vscode_exts[$key]}; then
                            opt_vscode_exts[$key]=false
                        else
                            opt_vscode_exts[$key]=true
                        fi
                        break
                    fi
                    ((i += 1))
                done
            done
        fi
    fi

    if $install_deps; then # install deps
        echo ""
        heading_1 "Installing dependencies"
        install_pkgs "${essential_deps[@]}"

        if ! pkg_installed "yay"; then
            tmp_dir=/tmp/yay # install yay
            install_pkgs base-devel go
            if [ ! -n "${tmp_dir}" ]; then
                rm -rf "${tmp_dir}"
            fi
            git clone "https://aur.archlinux.org/yay.git" "${tmp_dir}"
            (cd "${tmp_dir}" && makepkg -si)
        fi

        if ! grep -q "chaotic-aur" "/etc/pacman.conf"; then
            sudo pacman-key --init # enable chaotic-aur
            sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
            sudo pacman-key --lsign-key 3056513887B78AEB
            sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
            sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
            echo "
[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist" | \
                sudo tee -a /etc/pacman.conf > /dev/null
            sudo pacman -Syu --noconfirm
        fi

        if ! pkg_installed "zsh"; then # install omz
            install_pkgs zsh zsh-completions
            sh -c \
                "$(curl -fsSL https://raw.github.com/robbyrussell/oh-my-zsh/master/tools/install.sh)" \
                "" --unattended
            chsh -s "$(which zsh)"
        fi

        install_pkgs "${deps[@]}"
        install_aur_pkgs "${aur_deps[@]}"
    fi

    if $install_opt_deps; then
        echo ""
        heading_1 "Installing optional dependencies"
        install_pkgs "${opt_deps[@]}"
    fi

    echo ""
    heading_1 "Copying files"
    # copy files
    [ -d "${TARGET_DIR}" ] && rm -rf "${TARGET_DIR}"
    mkdir -p "${TARGET_DIR}"
    for d in "${dirs[@]}"; do
        cp -R "${REPO_DIR}/${d}" "${TARGET_DIR}/${d}"
        announce "Copied ${COL_HLIGHT_1}${REPO_DIR}/${d}${COL_RESET} to ${COL_HLIGHT_1}${TARGET_DIR}/${d}${COL_RESET}"
    done
    echo ""
    mkdir -p "${BIN_DIR}"
    for e in "${exes[@]}"; do
        tmp_file="/tmp/${e}"
        install -Dm755 "${REPO_DIR}/bin/${e}" "${BIN_DIR}/${e}"
        echo "#!/usr/bin/env bash
source \"${ENV_FILE}\"
${BIN_DIR}/${e} \"\${@}\"" \
            >"${tmp_file}"
        sudo install -Dm755 "${tmp_file}" "/usr/bin/${e}"
        rm "${tmp_file}"
        announce "Installed binary ${COL_HLIGHT_1}${e}${COL_RESET}"
    done
    echo ""

    echo "export YZSHELL_DATA_DIR=${HOME}/.local/share/yzshell
export YZSHELL_ENV_FILE=${HOME}/.local/share/yzshell/env
export YZSHELL_LIB_DIR=${HOME}/.local/share/yzshell/lib
export YZSHELL_PYTHON_LIB_DIR=${HOME}/.local/share/yzshell/lib/python
export YZSHELL_BASH_LIB_DIR=${HOME}/.local/share/yzshell/lib/bash
export YZSHELL_STOW_DIR=${HOME}/.dotfiles
export YZSHELL_CONF_DIR=${HOME}/.config/yzshell
export YZSHELL_CONF_FILE=${HOME}/.config/yzshell/config.json
export YZSHELL_DEFAULT_CONF_FILE=${HOME}/.local/share/yzshell/misc/default-config.json
export YZSHELL_EWW_DIR=${HOME}/.config/eww
export YZSHELL_SCRIPT_DIR=${HOME}/.local/share/yzshell/scripts
export YZSHELL_EWW_SCRIPT_DIR=${HOME}/.local/share/yzshell/scripts/eww
export YZSHELL_COLOURS_DIR=${HOME}/.local/share/yzshell/colourschemes
export YZSHELL_TEMPLATES_DIR=${HOME}/.local/share/yzshell/templates
export YZSHELL_CACHE_DIR=${HOME}/.cache/yzshell
export YZSHELL_TEMPLATE_CACHE_DIR=${HOME}/.cache/yzshell/built_templates
export YZSHELL_WALLPAPER_CACHE_DIR=${HOME}/.cache/yzshell/wallpapers
export YZSHELL_WALLPAPER_LOCKFILE=${HOME}/.cache/yzshell/wallpapers.lock
export YZSHELL_REMINDERS_FILE=${HOME}/.config/yzshell/reminders.json" | tee "${ENV_FILE}" > /dev/null

    if ! $skip_configuration; then                                 # configuration 2
        [ ! -f "${SYS_ENV_FILE}" ] && sudo touch "${SYS_ENV_FILE}" # global env vars
        for key in "${!global_env_vars[@]}"; do
            if grep -q "${key}" "${SYS_ENV_FILE}"; then
                sudo gawk -i inplace "!/${key}/" "${SYS_ENV_FILE}"
            else
                echo "${key}=${global_env_vars[$key]}" |
                sudo tee -a "${SYS_ENV_FILE}"
            fi
        done

        sudo ln -sf /usr/share/fontconfig/conf.avail/10-nerd-font-symbols.conf \
            /etc/fonts/conf.d/

        sudo mv /etc/greetd/config.toml /etc/greetd/config.toml.bak # greetd
        echo "
[terminal]
vt = 1

[default_session]
command = \"agreety --cmd start-hyprland\"
user = \"greeter\"

[initial_session]
command = \"start-hyprland\"
user = \"$(whoami)\"" | \
            sudo tee /etc/greetd/config.toml > /dev/null

        echo ""
        for s in "${services_disable[@]}"; do # services
            sudo systemctl disable --now "${s}"
            announce "Disabled service ${COL_ERR}${s}${COL_RESET}"
        done

        for s in "${services_enable[@]}"; do
            sudo systemctl enable --now "${s}"
            announce "Enabled service ${COL_HLIGHT_1}${s}${COL_RESET}"
        done

        for s in "${services_enable_user[@]}"; do
            systemctl enable --user --now "${s}"
            announce "Enabled user service ${COL_HLIGHT_1}${s}${COL_RESET}"
        done

        zen_dir="${HOME}/.config/zen" # zen browser
        zen_profile_dir="${zen_dir}/${ZEN_PROFILE}"
        if [ ! -d "${zen_profile_dir}" ]; then
            echo ""
            zen-browser -CreateProfile "${ZEN_PROFILE} ${zen_profile_dir}" \
                --headless \
                --screenshot /dev/null
            echo ""
            announce "Created Zen browser profile"
        fi

        echo ""
        heading_1 "Installing Zen browser extensions"
        profile_dir="${HOME}/.config/zen/${ZEN_PROFILE}"
        [ ! -d "${profile_dir}" ] && mkdir -p "${profile_dir}"
        for key in "${!zen_exts_enabled[@]}"; do
            if [[ "${zen_exts_enabled[$key]}" == true ]]; then
                target="${profile_dir}/${zen_exts[$key]}.xpi"
                if [ ! -f "${target}" ]; then
                    wget -O "${target}" \
                        "https://addons.mozilla.org/firefox/downloads/latest/${zen_exts[$key]}/latest.xpi"
                    [[ $? -ne 0 ]] && \
                        announce "Error: could not install extension ${COL_ERR}${key}${COL_RESET}!"
                else
                    announce "Extension ${COL_HLIGHT_1}${key}${COL_RESET} already installed, skipping."
                fi
            fi
        done

        if $install_opt_deps; then
            echo ""
            heading_1 "Installing VsCodium extensions"
            for key in "${!opt_vscode_exts[@]}"; do # vscode extensions
                ${opt_vscode_exts[$key]} && vscode_exts+=("$key")
            done
            for ext in "${vscode_exts[@]}"; do
                code --install-extension "${ext}"
            done
        fi
    fi

    [[ "$(yzconf get profile_image)" == "none" ]] && \
        yzconf set profile_image "${HOME}/.local/share/yzshell/assets/images/profile_image.jpg"
    [[ "$(yzconf get screenshot_dir)" == "none" ]] && \
        yzconf set screenshot_dir "${HOME}/pic/screenshots"
    [[ "$(yzconf get recording_dir)" == "none" ]] && \
        yzconf set recording_dir "${HOME}/vid/recordings"
    [[ "$(yzconf get music_dir)" == "none" ]] && \
        yzconf set music_dir "${HOME}/mu"
    [[ "$(yzconf get wallpaper_dir)" == "none" ]] && \
        yzconf set wallpaper_dir "${HOME}/.local/share/yzshell/assets/images/wallpapers"

    yzconf deploy_configs -r
    pgrep --quiet Hyprland && exec yzshell reload >/dev/null 2>&1 & disown
    echo ""
    announce "Installation complete! Reboot to launch yzshell."
}

function pkg_installed() {
    if pacman -Qi "${1}" >/dev/null 2>&1; then
        return 0
    fi
    return 1
}

function install_pkgs() {
    pkgs=()
    for pkg in "${@}"; do
        ! pkg_installed "${pkg}" && pkgs+=("${pkg}")
    done
    [ "${#pkgs[@]}" -gt 0 ] &&
    sudo pacman -S --needed --noconfirm "${pkgs[@]}"
}

function install_aur_pkgs() {
    pkgs=()
    for pkg in "${@}"; do
        ! pkg_installed "${pkg}" && pkgs+=("${pkg}")
    done
    [ "${#pkgs[@]}" -gt 0 ] && \
        yay -S --needed --noconfirm --norebuild --noredownload "${pkgs[@]}"
}

# -- FORMATTING -- #

function parenthesis() {
    echo -n "${COL_PARENS}(${*})${COL_RESET}"
}

# -- INPUT/OUTPUT -- #

function heading_1() {
    echo -e "${COL_HEADINGS} --- ${*^^} --- ${COL_RESET}\n"
}

function heading_2() {
    echo -e "${COL_HEADINGS} -- ${*^^} -- ${COL_RESET}\n"
}

function prompt() {
    read -r -p "${PROMPT_START} ${*} ${PROMPT_END} " buf
    echo "$buf"
}

function print_numbered_list() {
    i=1
    for arg in "${@}"; do
        echo "${COL_HLIGHT_2}${i})${COL_RESET} ${arg}"
        ((i += 1))
    done
    echo ""
    return $i
}

function choose() {
    min=1
    r=null
    range=$(parenthesis "${min}-${1}")
    while true; do
        r=$(prompt "Select an option ${range}")
        [[ ! $r =~ ^[0-9]+$ ]] && continue
        [[ ! $r -ge $min ]] && continue
        [[ ! $r -le ${1} ]] && continue
        break
    done
    return $r
}

function announce() {
    echo -e "${PROMPT_START} ${*}"
}

main "${@}"
