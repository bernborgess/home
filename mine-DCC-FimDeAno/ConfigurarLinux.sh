
#!/usr/bin/env bash

cd -- "$(dirname -- "$(realpath -- "$0")")" || exit 1

if [[ ! -d "mods" || ! -f "_configurador/Configurar.sh" ]]; then
    echo "Este arquivo precisa estar na pasta do perfil do Minecraft,"
    echo 'junto das pastas "mods", "config" e "_configurador".'
    echo "Extraia o pacote inteiro na pasta do perfil."
    echo
    read -rp "Pressione Enter para sair..."
    exit 1
fi

ATUAL="Normal"

if [[ -f "_configurador/preset-atual.txt" ]]; then
    IFS= read -r ATUAL < "_configurador/preset-atual.txt" || true
fi

clear

echo "=========================================================="
echo "  SURVIVAL PLUS - escolha a configuracao do modpack"
echo "=========================================================="
echo
echo "  Configuracao atual: $ATUAL"
echo
echo "  [1] LITE   - para PC fraco / notebook / video integrado"
echo "               8 chunks, 60 FPS, graficos reduzidos"
echo
echo "  [2] NORMAL - experiencia completa, todos os mods"
echo "               12 chunks, 120 FPS, graficos bonitos"
echo
echo "  Feche o Minecraft antes de continuar."
echo

while true; do
    read -rp "Digite 1 (Lite) ou 2 (Normal): " escolha

    case "$escolha" in
        1) PRESET="Lite"; break ;;
        2) PRESET="Normal"; break ;;
        *) echo "Opcao invalida. Tente novamente." ;;
    esac
done

echo

bash "_configurador/Configurar.sh" "$PRESET"
STATUS=$?

if [[ $STATUS -ne 0 ]]; then
    echo
    echo "Nao foi possivel concluir. Leia a mensagem acima."
fi

echo
read -rp "Pressione Enter para sair..."
exit "$STATUS"

