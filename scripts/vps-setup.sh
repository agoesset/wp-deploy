#!/bin/bash
#===============================================================================
#
#          FILE: vps-setup.sh
#
#         USAGE: ./vps-setup.sh [options]
#
#   DESCRIPTION: Dynamic VPS Setup Script for WordPress Hosting
#                Originally based on WPBogor Meetup-08 Tutorial
#
#       OPTIONS: --help    Show help message
#                --version Show version
#
#        AUTHOR: Akah Martono and wp-deploy contributors
#       VERSION: 1.0.0
#===============================================================================

set -e

#===============================================================================
# Configuration
#===============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="${SCRIPT_DIR}/lib"
# shellcheck disable=SC2034  # available to sourced libs / future use
TEMPLATES_DIR="${SCRIPT_DIR}/templates"
# shellcheck disable=SC2034  # available to sourced libs / future use
LOG_FILE="/var/log/vps-setup.log"
VERSION="1.0.1"

# PHP Version
PHP_VERSION="8.3"

#===============================================================================
# Load Libraries
#===============================================================================
source "${LIB_DIR}/colors.sh"
source "${LIB_DIR}/helpers.sh"
source "${LIB_DIR}/rollback.sh"
source "${LIB_DIR}/vps-security.sh"
source "${LIB_DIR}/webserver.sh"
source "${LIB_DIR}/wordpress.sh"
source "${LIB_DIR}/caching.sh"
source "${LIB_DIR}/site-cleanup.sh"
source "${LIB_DIR}/performance.sh"
source "${LIB_DIR}/security-enhanced.sh"
source "${LIB_DIR}/ssh-keys.sh"

#===============================================================================
# Main Menu Functions
#===============================================================================

show_banner() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
 ╔═════════════════════════════════════════════════════╗
 ║                                                     ║
 ║              ██╗   ██╗██████╗ ███████╗              ║
 ║              ██║   ██║██╔══██╗██╔════╝              ║
 ║              ██║   ██║██████╔╝███████╗              ║
 ║              ╚██╗ ██╔╝██╔═══╝ ╚════██║              ║
 ║               ╚████╔╝ ██║     ███████║              ║
 ║                ╚═══╝  ╚═╝     ╚══════╝              ║
 ║                                                     ║
 ║      ███████╗███████╗████████╗██╗   ██╗██████╗      ║
 ║      ██╔════╝██╔════╝╚══██╔══╝██║   ██║██╔══██╗     ║
 ║      ███████╗█████╗     ██║   ██║   ██║██████╔╝     ║
 ║      ╚════██║██╔══╝     ██║   ██║   ██║██╔═══╝      ║
 ║      ███████║███████╗   ██║   ╚██████╔╝██║          ║
 ║      ╚══════╝╚══════╝   ╚═╝    ╚═════╝ ╚═╝          ║
 ║                                                     ║
 ║        Dynamic VPS Setup for WordPress Hosting      ║
 ║               Based on WPBogor Meetup-08            ║
 ║                       v1.0.1                        ║
 ║                                                     ║
 ╚═════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

show_main_menu() {
    echo ""
    echo -e "${BOLD}Main Menu${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    echo -e "  ${GREEN}1.${NC} 🔐 Initial VPS Setup (Security)"
    echo -e "  ${GREEN}2.${NC} 🌐 Install Webserver Stack"
    echo -e "  ${GREEN}3.${NC} 📝 Add WordPress Site"
    echo -e "  ${GREEN}4.${NC} 🚀 Setup Caching (Redis & WP Super Cache)"
    echo -e "  ${GREEN}5.${NC} ⏰ Setup Cron"
    echo -e "  ${GREEN}6.${NC} 📦 Full Installation (Security + Stack + Redis)"
    echo ""
    echo -e "  ${YELLOW}7.${NC} 📋 List WordPress Sites"
    echo -e "  ${RED}8.${NC} 🗑️  Delete WordPress Site"
    echo -e "  ${MAGENTA}9.${NC} ⚡ Performance Tuning"
    echo -e "  ${BLUE}s.${NC} 🛡️  Security Hardening"
    echo -e "  ${CYAN}k.${NC} 🔑 SSH Key Management"
    echo ""
    echo -e "  ${YELLOW}i.${NC} ℹ️  System Information"
    echo -e "  ${RED}0.${NC} 🚪 Exit"
    echo ""
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo -e "  ${DIM}Tip: tekan Enter tanpa mengetik untuk memakai nilai default.${NC}"
    echo ""
}

show_security_menu() {
    echo ""
    echo -e "${BOLD}🔒 VPS Security Setup${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    echo -e "  ${GREEN}1.${NC} Setup Timezone"
    echo -e "  ${GREEN}2.${NC} Update Software Packages"
    echo -e "  ${GREEN}3.${NC} Install & Configure Firewall (UFW)"
    echo -e "  ${GREEN}4.${NC} Install Fail2ban"
    echo -e "  ${GREEN}5.${NC} Run All Basic Security Setup"
    echo ""
    echo -e "  ${YELLOW}6.${NC} Harden SSH Configuration"
    echo -e "  ${YELLOW}7.${NC} Setup Auto Security Updates"
    echo -e "  ${YELLOW}8.${NC} Configure Fail2ban for WordPress"
    echo -e "  ${YELLOW}9.${NC} Harden Database Security"
    echo -e "  ${YELLOW}10.${NC} Run Security Audit"
    echo ""
    echo -e "  ${RED}11.${NC} 🛡️  Run ALL Security Hardening"
    echo ""
    echo -e "  ${RED}0.${NC} Back to Main Menu"
    echo ""
    echo -e "${DIM}─────────────────────────────────────────${NC}"
}

show_webserver_menu() {
    echo ""
    echo -e "${BOLD}🌐 Webserver Stack Installation${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    echo -e "  ${GREEN}1.${NC} Install NGINX"
    echo -e "  ${GREEN}2.${NC} Install PHP ${PHP_VERSION}"
    echo -e "  ${GREEN}3.${NC} Install MariaDB"
    echo -e "  ${GREEN}4.${NC} Install Certbot (Let's Encrypt)"
    echo -e "  ${GREEN}5.${NC} Install WP-CLI"
    echo -e "  ${GREEN}6.${NC} Install Full Stack (All of the above)"
    echo ""
    echo -e "  ${RED}0.${NC} Back to Main Menu"
    echo ""
    echo -e "${DIM}─────────────────────────────────────────${NC}"
}

show_caching_menu() {
    echo ""
    echo -e "${BOLD}⚡ Caching Setup${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    echo -e "  ${GREEN}1.${NC} Install Redis Server"
    echo -e "  ${GREEN}2.${NC} Configure NGINX for WP Super Cache"
    echo -e "  ${GREEN}3.${NC} Install Redis + info WP Super Cache"
    echo ""
    echo -e "  ${RED}0.${NC} Back to Main Menu"
    echo ""
    echo -e "${DIM}─────────────────────────────────────────${NC}"
}

#===============================================================================
# Menu Handlers
#===============================================================================

handle_security_menu() {
    local choice
    while true; do
        show_banner
        show_security_menu
        choice=$(input_prompt "Pilih opsi [0-11]: " "")

        case $choice in
            1) setup_timezone ;;
            2) update_packages ;;
            3) install_ufw ;;
            4) install_fail2ban ;;
            5)
                info "Running all basic security setup..."
                setup_timezone
                update_packages
                install_ufw
                install_fail2ban
                success "All basic security setup completed!"
                ;;
            6) harden_ssh ;;
            7) setup_auto_updates ;;
            8) setup_fail2ban_wordpress ;;
            9) harden_database ;;
            10) security_audit ;;
            11) run_all_security_hardening ;;
            0) break ;;
            *) error "Invalid option. Please try again." ;;
        esac

        if [[ "$choice" != "0" ]]; then
            echo ""
            pause
        fi
    done
}

handle_webserver_menu() {
    local choice
    while true; do
        show_banner
        show_webserver_menu
        choice=$(input_prompt "Pilih opsi [0-6]: " "")

        case $choice in
            1) install_nginx ;;
            2) install_php ;;
            3) install_mariadb ;;
            4) install_certbot ;;
            5) install_wpcli ;;
            6)
                info "Installing full webserver stack..."
                install_nginx
                install_php
                install_mariadb
                install_certbot
                install_wpcli
                success "Full webserver stack installed!"
                ;;
            0) break ;;
            *) error "Invalid option. Please try again." ;;
        esac

        if [[ "$choice" != "0" ]]; then
            echo ""
            pause
        fi
    done
}

handle_wordpress_menu() {
    show_banner
    echo ""
    echo -e "${BOLD}📝 Add New WordPress Site${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""

    # Collect site information
    local domain username db_name db_user db_pass site_title admin_user admin_email admin_pass

    while true; do
        domain=$(input_prompt "Domain name (e.g., example.com)" "")
        if [[ -z "$domain" ]]; then
            error "Domain is required!"
            return 1
        fi
        if validate_domain "$domain"; then
            break
        fi
        error "Invalid domain: ${domain} (contoh: example.com atau sub.example.co.id)"
    done

    # Validate domain format
    if ! validate_domain "$domain"; then
        error "Invalid domain format: ${domain}"
        error "Domain must be valid (e.g., example.com, sub.example.co.id)"
        return 1
    fi

    # Generate defaults based on domain
    local domain_safe="${domain//[.-]/_}"
    
    username=$(input_prompt "Linux username" "${domain_safe}")
    db_name=$(input_prompt "Database name" "${domain_safe}_db")
    db_user=$(input_prompt "Database user" "${domain_safe}_user")
    db_pass=$(input_prompt "Database password (kosongkan untuk pakai default)" "$(generate_password 16)")
    site_title=$(input_prompt "Site title" "My WordPress Site")
    admin_user=$(input_prompt "Admin username" "admin")
    admin_email=$(input_prompt "Admin email" "admin@${domain}")
    admin_pass=$(input_prompt "Admin password (kosongkan untuk pakai default)" "$(generate_password 16)")

    # Confirm
    echo ""
    echo -e "${YELLOW}Please review the configuration:${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo -e "  ${BOLD}Site${NC}"
    echo -e "  Domain:          ${CYAN}${domain}${NC}  (https://www.${domain})"
    echo -e "  Site Title:      ${CYAN}${site_title}${NC}"
    echo -e "  Username:        ${CYAN}${username}${NC}  (/home/${username}/${domain})"
    echo ""
    echo -e "  ${BOLD}Database${NC}"
    echo -e "  Database Name:   ${CYAN}${db_name}${NC}"
    echo -e "  Database User:   ${CYAN}${db_user}${NC}"
    echo -e "  Database Pass:   ${CYAN}${db_pass}${NC}"
    echo ""
    echo -e "  ${BOLD}WordPress Admin${NC}"
    echo -e "  Admin URL:       ${CYAN}https://www.${domain}/wp-admin${NC}"
    echo -e "  Admin User:      ${CYAN}${admin_user}${NC}"
    echo -e "  Admin Email:     ${CYAN}${admin_email}${NC}"
    echo -e "  Admin Pass:      ${CYAN}${admin_pass}${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""

    if confirm "Proceed with this configuration?"; then
        add_wordpress_site "$domain" "$username" "$db_name" "$db_user" "$db_pass" \
                          "$site_title" "$admin_user" "$admin_email" "$admin_pass"

        echo ""
        info "Langkah selanjutnya (opsional):"
        echo "  - Menu 4 (Caching): Redis object cache + WP Super Cache untuk ${domain}"
        echo "  - Menu 5 (Cron): aktifkan server-side WP-Cron untuk ${domain}"
    else
        warning "Site creation cancelled."
    fi

    echo ""
    pause
}

handle_caching_menu() {
    local choice
    while true; do
        show_banner
        show_caching_menu
        choice=$(input_prompt "Pilih opsi [0-3]: " "")

        case $choice in
            1) install_redis ;;
            2) 
                local domain
                domain=$(input_prompt "Domain for WP Super Cache config (e.g., example.com)" "")
                if [[ -n "$domain" ]]; then
                    configure_wsc_nginx "$domain"
                fi
                ;;
            3)
                install_redis
                info "Note: WP Super Cache NGINX config must be done per-site."
                ;;
            0) break ;;
            *) error "Invalid option. Please try again." ;;
        esac

        if [[ "$choice" != "0" ]]; then
            echo ""
            pause
        fi
    done
}

handle_cron_menu() {
    show_banner
    echo ""
    echo -e "${BOLD}⏰ Setup WordPress Cron${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""

    local username domain
    username=$(input_prompt "Site username (Linux user, e.g., example_com)" "")
    domain=$(input_prompt "Site domain (e.g., example.com)" "")

    if [[ -z "$username" || -z "$domain" ]]; then
        error "Username and domain are required!"
    elif [[ ! -d "/home/${username}/${domain}/public" ]]; then
        error "Site not found: /home/${username}/${domain}/public"
        info "Pastikan site sudah dibuat lewat menu 3 (Add WordPress Site)."
    else
        setup_wp_cron "$username" "$domain"
    fi

    echo ""
    pause
}

handle_delete_site_menu() {
    show_banner
    echo ""
    echo -e "${BOLD}🗑️  Delete WordPress Site${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    
    # First show list of sites
    list_wordpress_sites
    echo ""
    
    # Get site details for deletion
    local domain username db_name delete_db delete_ssl
    
    domain=$(input_prompt "Domain to delete (e.g., example.com)" "")
    if [[ -z "$domain" ]]; then
        error "Domain is required!"
        return 1
    fi
    
    # Try to auto-detect username from NGINX config
    local detected_user=""
    local nginx_conf="/etc/nginx/sites-available/${domain}"
    if [[ -f "$nginx_conf" ]]; then
        detected_user=$(grep -oP 'fastcgi_pass unix:/run/php/php-\K[^.]+' "$nginx_conf" | head -1)
    fi
    
    if [[ -n "$detected_user" ]]; then
        info "Detected username: ${detected_user}"
        username=$(input_prompt "Linux username" "${detected_user}")
    else
        username=$(input_prompt "Linux username" "")
    fi
    
    if [[ -z "$username" ]]; then
        error "Username is required!"
        return 1
    fi
    
    # Auto-detect database name from user convention
    local detected_db="${username}_db"
    db_name=$(input_prompt "Database name" "${detected_db}")
    
    # Ask about additional cleanup
    echo ""
    echo -e "${YELLOW}Additional cleanup options:${NC}"
    echo ""
    
    if confirm "Delete database and database user?"; then
        delete_db="true"
    else
        delete_db="false"
        info "Database will be preserved"
    fi
    
    if confirm "Delete SSL certificate?"; then
        delete_ssl="true"
    else
        delete_ssl="false"
        info "SSL certificate will be preserved"
    fi
    
    # Final confirmation
    echo ""
    warning "═══════════════════════════════════════════════════════════"
    warning "  ⚠️  WARNING: This action is IRREVERSIBLE!"
    warning "═══════════════════════════════════════════════════════════"
    echo ""
    echo -e "  ${RED}The following will be permanently deleted:${NC}"
    echo -e "    • Linux user: ${CYAN}${username}${NC}"
    echo -e "    • Home directory: ${CYAN}/home/${username}${NC}"
    echo -e "    • NGINX configuration: ${CYAN}${domain}${NC}"
    echo -e "    • PHP-FPM pool: ${CYAN}${username}${NC}"
    [[ "$delete_db" == "true" ]] && echo -e "    • Database: ${CYAN}${db_name}${NC}"
    [[ "$delete_ssl" == "true" ]] && echo -e "    • SSL certificate: ${CYAN}${domain}${NC}"
    echo ""
    warning "═══════════════════════════════════════════════════════════"
    echo ""
    
    if ! confirm "Are you absolutely sure you want to delete this site?"; then
        info "Deletion cancelled"
        return 0
    fi
    
    # Double confirmation for destructive action
    echo ""
    local confirm_input
    confirm_input=$(input_prompt "Type the domain to confirm deletion" "")
    
    if [[ "$confirm_input" != "$domain" ]]; then
        error "Confirmation failed. Domain mismatch."
        info "Deletion cancelled"
        return 1
    fi
    
    # Proceed with deletion
    delete_wordpress_site "$domain" "$username" "$db_name" "$delete_db" "$delete_ssl"
    
    echo ""
    pause
}

handle_performance_menu() {
    while true; do
        show_banner
        echo ""
        echo -e "${BOLD}⚡ Performance Tuning${NC}"
        echo -e "${DIM}─────────────────────────────────────────${NC}"
        echo ""
        echo -e "  ${GREEN}1.${NC} 📊 Show Server Resources"
        echo -e "  ${GREEN}2.${NC} 🔧 Tune NGINX Configuration"
        echo -e "  ${GREEN}3.${NC} 🐘 Tune PHP-FPM Configuration"
        echo -e "  ${GREEN}4.${NC} ⚙️  Tune OPCache"
        echo -e "  ${GREEN}5.${NC} 🚀 Apply All Optimizations"
        echo ""
        echo -e "  ${RED}0.${NC} Back to Main Menu"
        echo ""
        echo -e "${DIM}─────────────────────────────────────────${NC}"
        
        local choice
        choice=$(input_prompt "Pilih opsi [0-5]: " "")
        
        case $choice in
            1) show_server_resources ;;
            2) tune_nginx_performance ;;
            3) tune_php_fpm ;;
            4) tune_opcache ;;
            5) tune_all_performance ;;
            0) break ;;
            *) error "Invalid option. Please try again." ;;
        esac
        
        if [[ "$choice" != "0" ]]; then
            echo ""
            pause
        fi
    done
}

show_system_info() {
    show_banner
    echo ""
    echo -e "${BOLD}ℹ️  System Information${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    
    echo -e "  ${CYAN}Hostname:${NC}    $(hostname)"
    echo -e "  ${CYAN}OS:${NC}          $(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release 2>/dev/null | cut -d'"' -f2 || echo unknown)"
    echo -e "  ${CYAN}Kernel:${NC}      $(uname -r)"
    echo -e "  ${CYAN}CPU Cores:${NC}   $(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo unknown)"
    echo -e "  ${CYAN}Memory:${NC}      $(free -h 2>/dev/null | awk '/^Mem:/ {print $2}' || echo unknown)"
    echo -e "  ${CYAN}Disk:${NC}        $(df -h / | awk 'NR==2 {print $2 " total, " $3 " used, " $4 " free"}')"
    echo -e "  ${CYAN}Uptime:${NC}      $(uptime -p 2>/dev/null | sed 's/up //' || uptime)"
    echo ""
    
    echo -e "${BOLD}Installed Services:${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    
    check_service_status "nginx"
    check_service_status "php${PHP_VERSION}-fpm"
    check_service_status "mariadb"
    check_service_status "redis-server"
    check_service_status "ufw"
    check_service_status "fail2ban"
    
    echo ""
    pause
}

check_service_status() {
    local service="$1"
    if command -v systemctl &>/dev/null; then
        if systemctl is-active --quiet "$service" 2>/dev/null; then
            echo -e "  ${GREEN}●${NC} ${service} is ${GREEN}running${NC}"
        elif systemctl is-enabled --quiet "$service" 2>/dev/null; then
            echo -e "  ${YELLOW}○${NC} ${service} is ${YELLOW}stopped${NC}"
        else
            echo -e "  ${DIM}○${NC} ${service} ${DIM}not installed${NC}"
        fi
    else
        echo -e "  ${DIM}○${NC} ${service} ${DIM}systemctl tidak tersedia${NC}"
    fi
}

#===============================================================================
# Full Installation
#===============================================================================

full_installation() {
    show_banner
    echo ""
    echo -e "${BOLD}📦 Full Installation${NC}"
    echo -e "${DIM}─────────────────────────────────────────${NC}"
    echo ""
    warning "This will install and configure:"
    echo "  - Security (Timezone, Updates, UFW, Fail2ban)"
    echo "  - Webserver Stack (NGINX, PHP, MariaDB, Certbot, WP-CLI)"
    echo "  - Redis for Object Caching"
    echo ""
    info "Belum termasuk: Add WordPress Site (menu 3) dan Setup Cron (menu 5)."
    echo ""

    if ! confirm "Do you want to proceed with full installation?"; then
        return
    fi

    # Security
    info "Step 1/3: Setting up VPS Security..."
    setup_timezone
    update_packages
    install_ufw
    install_fail2ban

    # Webserver Stack
    info "Step 2/3: Installing Webserver Stack..."
    install_nginx
    install_php
    install_mariadb
    install_certbot
    install_wpcli

    # Caching
    info "Step 3/3: Setting up Caching..."
    install_redis

    echo ""
    success "═══════════════════════════════════════════════════════════"
    success "  Full installation completed successfully!"
    success "  You can now add WordPress sites using option 3."
    success "═══════════════════════════════════════════════════════════"
    echo ""
    pause
}

#===============================================================================
# Main Function
#===============================================================================

main() {
    # Check for command line arguments
    case "${1:-}" in
        --help|-h)
            echo "VPS Setup Script v${VERSION}"
            echo ""
            echo "Usage: $0 [options]"
            echo ""
            echo "Options:"
            echo "  --help, -h     Show this help message"
            echo "  --version, -v  Show version"
            echo ""
            exit 0
            ;;
        --version|-v)
            echo "VPS Setup Script v${VERSION}"
            exit 0
            ;;
    esac

    # Clean Ctrl+C handling
    trap 'echo ""; error "Dibatalkan oleh user."; exit 130' INT

    # Pre-flight checks
    check_root
    check_os

    # Main menu loop
    local choice
    while true; do
        show_banner
        show_main_menu
        choice=$(input_prompt "Pilih opsi [0-9, s, k, i]: " "")

        case $choice in
            1) handle_security_menu ;;
            2) handle_webserver_menu ;;
            3) handle_wordpress_menu ;;
            4) handle_caching_menu ;;
            5) handle_cron_menu ;;
            6) full_installation ;;
            7) list_wordpress_sites ;;
            8) handle_delete_site_menu ;;
            9) handle_performance_menu ;;
            s|S) run_all_security_hardening ;;
            k|K) handle_ssh_key_menu ;;
            i|I) show_system_info ;;
            0)
                echo ""
                success "Terima kasih sudah memakai VPS Setup Script!"
                echo ""
                exit 0
                ;;
            *)
                error "Invalid option. Please try again."
                sleep 1
                ;;
        esac
    done
}

# Run main function
main "$@"
