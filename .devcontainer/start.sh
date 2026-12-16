#!/usr/bin/env bash
# postStartCommand — roda em todo boot. Sobe o banco e o servidor, e se auto-cura:
# o /var/lib/mysql fica dentro do container e some num rebuild/restart do Codespace,
# mas moodle/config.php e moodledata/ ficam em /workspaces e sobrevivem.
set -euo pipefail

WORKSPACE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MOODLE_DIR="$WORKSPACE/moodle"
CLI="$MOODLE_DIR/admin/cli"
TOOLS_DIR="$WORKSPACE/tools"

db() { mysql -umoodle -pmoodle -h127.0.0.1 moodle -e "$1" >/dev/null 2>&1; }

# moodle-dev-tools é clonado só uma vez (setup.sh, na criação/prebuild). Aqui, em todo
# boot, puxamos a versão atual do repo (ff-only: nunca conflita, pois o aluno nunca edita
# tools/ direto) e reaplicamos install-tools.sh — refaz os symlinks e recopia os arquivos
# de suporte do hook. Assim um Codespace já criado acompanha atualizações do dev-tools ao
# ser reaberto, sem precisar reconstruir.
if [ -d "$TOOLS_DIR/.git" ]; then
    # Clones antigos têm o phpstan.sh editado à mão pelo install-tools.sh antigo — descarta.
    git -C "$TOOLS_DIR" checkout -- . 2>/dev/null || true
    git -C "$TOOLS_DIR" pull --ff-only --quiet 2>/dev/null || true
    bash "$WORKSPACE/.devcontainer/install-tools.sh" >/dev/null 2>&1 || true
fi

sudo service mariadb start

sudo mysql <<'SQL' 2>/dev/null || true
CREATE DATABASE IF NOT EXISTS moodle DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'moodle'@'%' IDENTIFIED BY 'moodle';
GRANT ALL PRIVILEGES ON moodle.* TO 'moodle'@'%';
FLUSH PRIVILEGES;
SQL

if [ -f "$MOODLE_DIR/config.php" ]; then
    # Auto-cura: o site foi instalado mas o schema sumiu (reset do datadir num rebuild).
    if ! db "SELECT 1 FROM mdl_config LIMIT 1"; then
        echo "Banco vazio — reinstalando o schema do Moodle (~1 min)..."
        php "$CLI/install_database.php" --agree-license \
            --adminuser=admin --adminpass='Sandbox123!' \
            --adminemail='admin@example.invalid' \
            --fullname='Moodle Plugin Lab' --shortname='lab' --lang=en
    fi

    # Português do Brasil: baixa o pacote uma vez; garante o idioma padrão em todo boot
    # (o install_database.php acima deixa 'en' quando reinstala o schema).
    if db "SELECT 1 FROM mdl_config LIMIT 1"; then
        [ -d "$WORKSPACE/moodledata/lang/pt_br" ] || \
            php "$WORKSPACE/.devcontainer/moodle-langpack.php" pt_br || true
        php "$CLI/cfg.php" --name=lang --set=pt_br >/dev/null 2>&1 || true

        # O idioma do site não alcança o admin: a conta nasce com lang='en', e a preferência
        # do usuário vence depois do login. Troca uma vez só por banco (marca em mdl_config),
        # para não desfazer a escolha de quem voltar para o inglês.
        if [ -d "$WORKSPACE/moodledata/lang/pt_br" ]; then
            db "UPDATE mdl_user SET lang = 'pt_br'
                 WHERE username = 'admin' AND lang = 'en'
                   AND NOT EXISTS (SELECT 1 FROM mdl_config WHERE name = 'lab_admin_lang');
                INSERT IGNORE INTO mdl_config (name, value) VALUES ('lab_admin_lang', 'pt_br');" || true
        fi
    fi

    # Ambiente PHPUnit: reinstala se as tabelas phpu_ sumiram (mesmo motivo).
    if grep -q phpunit_prefix "$MOODLE_DIR/config.php" \
       && db "SELECT 1 FROM mdl_config LIMIT 1" \
       && ! db "SELECT 1 FROM phpu_config LIMIT 1"; then
        php "$MOODLE_DIR/public/admin/tool/phpunit/cli/init.php" >/dev/null 2>&1 || true
    fi
fi

# Servidor web embutido do PHP — via serve.sh (setsid, sobrevive ao lifecycle command).
bash "$WORKSPACE/.devcontainer/serve.sh"

echo "Moodle no ar: porta 8000  ·  admin / Sandbox123!"
