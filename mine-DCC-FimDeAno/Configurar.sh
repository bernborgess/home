
#!/usr/bin/env bash

# Survival Plus - Configurador Lite / Normal
# Requer Bash 4.3 ou superior.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
MODS_DIR="$ROOT/mods"
CONFIG_DIR="$ROOT/config"

if [[ $# -ne 1 || ( "$1" != "Lite" && "$1" != "Normal" ) ]]; then
    echo "Uso: bash Configurar.sh Lite|Normal"
    exit 1
fi

PRESET="$1"

# ---------- verificacoes ----------

if [[ ! -d "$MODS_DIR" ]]; then
    echo "Erro: pasta mods nao encontrada em $ROOT"
    exit 1
fi

# Verifica se o Minecraft deste perfil esta aberto.
if command -v pgrep >/dev/null 2>&1; then
    if pgrep -af 'java|javaw' 2>/dev/null |
        grep -F -- "$ROOT" >/dev/null; then
        echo "O Minecraft deste modpack esta aberto."
        echo "Feche o jogo e tente novamente."
        exit 1
    fi
fi

mkdir -p "$CONFIG_DIR"

echo "Aplicando preset $PRESET em: $ROOT"
echo

# ---------- 1. mods ----------

mods_lite=(
    'AmbientSounds_NEOFORGE_v6.3.11_mc1.21.1.jar'
    'chunksfadein-neoforge-3.0.26-1.21.jar'
    'CreativeCore_NEOFORGE_v2.13.56_mc1.21.1.jar'
    'entity_model_features-3.3.12-1.21-neoforge.jar'
    'entity_texture_features-7.2.7-1.21-neoforge.jar'
    'iris-neoforge-1.8.14-beta.1+mc1.21.1.jar'
    'mru-1.0.19+LTS+1.21.1+neoforge.jar'
    'notenoughanimations-neoforge-1.12.7-mc1.21.1.jar'
    'skinlayers3d-neoforge-1.11.4-mc1.21.1.jar'
    'sounds-2.4.22+lts+1.21.1-neoforge.jar'
)

changed=0

for jar in "${mods_lite[@]}"; do
    on="$MODS_DIR/$jar"
    off="$on.disabled"

    if [[ "$PRESET" == "Lite" ]]; then
        if [[ -f "$on" ]]; then
            [[ ! -f "$off" ]] || rm -f -- "$off"
            mv -- "$on" "$off"
            ((changed+=1))
        fi
    else
        if [[ -f "$off" ]]; then
            if [[ -f "$on" ]]; then
                rm -f -- "$off"
            else
                mv -- "$off" "$on"
                ((changed+=1))
            fi
        fi
    fi

    if [[ ! -f "$on" && ! -f "$off" ]]; then
        echo "  aviso: $jar nao existe nesta pasta (ignorado)"
    fi
done

if [[ "$PRESET" == "Lite" ]]; then
    verb="desativados"
else
    verb="reativados"
fi

echo "  mods: $changed $verb"

# ---------- utilitarios ----------

read_lines() {
    local file="$1"
    LINES=()

    if [[ -f "$file" ]]; then
        while IFS= read -r line || [[ -n "$line" ]]; do
            line="${line%$'\r'}"
            LINES+=("$line")
        done < "$file"
    fi
}

save_lines() {
    local file="$1"
    shift

    mkdir -p "$(dirname "$file")"

    local tmp
    tmp="$(mktemp "${file}.tmp.XXXXXX")"

    printf '%s\n' "$@" > "$tmp"
    mv -f -- "$tmp" "$file"
}

# Atualiza propriedades sem apagar outras configuracoes.
# Se a chave nao existir, adiciona ao final.
set_keys() {
    local file="$1"
    local separator="$2"
    local create="${3:-true}"
    local -n values="$4"

    if [[ ! -f "$file" && "$create" == "false" ]]; then
        return 1
    fi

    read_lines "$file"

    local key value escaped regex found i
    local -a result=()

    for key in "${!values[@]}"; do
        value="${values[$key]}"
        escaped="$(printf '%s' "$key" | sed 's/[][\/.^$*+?(){}|]/\\&/g')"

        if [[ "$separator" == ":" ]]; then
            regex="^([[:space:]]*${escaped}[[:space:]]*:[[:space:]]*).*"
        else
            regex="^([[:space:]]*${escaped}[[:space:]]*=[[:space:]]*).*"
        fi

        found=false

        for i in "${!LINES[@]}"; do
            if [[ "${LINES[$i]}" =~ $regex ]]; then
                result+=("${BASH_REMATCH[1]}$value")
                found=true
            else
                result+=("${LINES[$i]}")
            fi
        done

        if [[ "$found" == false ]]; then
            result+=("$key$separator$value")
        fi

        LINES=("${result[@]}")
        result=()
    done

    save_lines "$file" "${LINES[@]}"
    return 0
}

# ---------- 2. options.txt ----------

declare -A options

if [[ "$PRESET" == "Lite" ]]; then
    options=(
        [renderDistance]=8
        [simulationDistance]=5
        [maxFps]=60
        [enableVsync]=false
        [graphicsMode]=0
        [ao]=false
        [biomeBlendRadius]=0
        [entityDistanceScaling]=1.0
        [entityShadows]=false
        [particles]=0
        [renderClouds]='"false"'
        [mipmapLevels]=2
        [menuBackgroundBlurriness]=0
    )
else
    options=(
        [renderDistance]=12
        [simulationDistance]=12
        [maxFps]=120
        [enableVsync]=false
        [graphicsMode]=1
        [ao]=true
        [biomeBlendRadius]=2
        [entityDistanceScaling]=1.0
        [entityShadows]=true
        [particles]=0
        [renderClouds]='"true"'
        [mipmapLevels]=4
        [menuBackgroundBlurriness]=5
    )
fi

set_keys "$ROOT/options.txt" ":" true options
echo "  options.txt: graficos ajustados"

# ---------- 3. Potato Settings ----------

declare -A potato

if [[ "$PRESET" == "Lite" ]]; then
    potato=(
        [globalParticles]=REDUCED
        [globalAnimations]=VANILLA
        [animalAnimations]=VANILLA
        [monsterAnimations]=VANILLA
        [globalEntityRenderDistance]=0
        [mobRenderDistance]=64
        [itemRenderDistance]=24
        [otherEntityRenderDistance]=96
        [blockEntityRenderDistance]=48
        [createBlockEntityDistance]=48
        [mekanismBlockEntityDistance]=0
        [ae2BlockEntityDistance]=0
        [particleRenderDistance]=64
        [pauseAnimatedTextures]=false
        [createParticles]=REDUCED
        [mekanismParticles]=FOLLOW_GLOBAL
        [ae2Particles]=FOLLOW_GLOBAL
        [createAnimations]=VANILLA
        [hideFireOverlay]=false
        ['modParticles.cataclysm']=VANILLA
        ['modParticles.mowziesmobs']=VANILLA
        ['modParticles.legendary_monsters']=VANILLA
        ['modParticles.fdbosses']=VANILLA
        ['modParticles.aquamirae']=VANILLA
    )
else
    potato=(
        [globalParticles]=VANILLA
        [globalAnimations]=VANILLA
        [animalAnimations]=VANILLA
        [monsterAnimations]=VANILLA
        [globalEntityRenderDistance]=0
        [mobRenderDistance]=0
        [itemRenderDistance]=0
        [otherEntityRenderDistance]=0
        [blockEntityRenderDistance]=0
        [createBlockEntityDistance]=0
        [mekanismBlockEntityDistance]=0
        [ae2BlockEntityDistance]=0
        [particleRenderDistance]=0
        [pauseAnimatedTextures]=false
        [createParticles]=VANILLA
        [mekanismParticles]=FOLLOW_GLOBAL
        [ae2Particles]=FOLLOW_GLOBAL
        [createAnimations]=VANILLA
        [hideFireOverlay]=false
    )
fi

potato_lines=("# Survival Plus - $PRESET - Potato Settings 0.2.0")

for key in "${!potato[@]}"; do
    potato_lines+=("$key=${potato[$key]}")
done

save_lines "$CONFIG_DIR/potato-settings.properties" "${potato_lines[@]}"

echo "  Potato Settings: ok"

# ---------- 4. Sodium ----------

sod_path="$CONFIG_DIR/sodium-options.json"

if [[ "$PRESET" == "Lite" ]]; then
    weather='"FAST"'
    leaves='"FAST"'
    vignette=false
else
    weather='"DEFAULT"'
    leaves='"DEFAULT"'
    vignette=true
fi

if [[ -f "$sod_path" ]]; then
    sed -E \
        -e "s/(\"weather_quality\"[[:space:]]*:[[:space:]]*)(\"[^\"]*\"|true|false)/\1$weather/g" \
        -e "s/(\"leaves_quality\"[[:space:]]*:[[:space:]]*)(\"[^\"]*\"|true|false)/\1$leaves/g" \
        -e "s/(\"enable_vignette\"[[:space:]]*:[[:space:]]*)(true|false)/\1$vignette/g" \
        "$sod_path" > "$sod_path.tmp"

    mv -f -- "$sod_path.tmp" "$sod_path"
else
    cat > "$sod_path" <<EOF
{"quality":{"weather_quality":$weather,"leaves_quality":$leaves,"enable_vignette":$vignette},"performance":{"chunk_build_defer_mode":"ALWAYS","animate_only_visible_textures":true,"use_entity_culling":true,"use_fog_occlusion":true,"use_block_face_culling":true}}
EOF
fi

echo "  Sodium: ok"

# ---------- 5. Flywheel ----------

if [[ "$PRESET" == "Lite" ]]; then
    flywheel='"FLAT"'
    fadein=false
else
    flywheel='"SMOOTH"'
    fadein=true
fi

declare -A flywheel_values=(
    [lightSmoothness]="$flywheel"
)

if set_keys "$CONFIG_DIR/flywheel-client.toml" " = " false flywheel_values; then
    echo "  Flywheel (Create): ok"
fi

# ---------- 6. Chunks Fade In ----------

declare -A fade_values=(
    ['mod-enabled']="$fadein"
)

if set_keys "$CONFIG_DIR/chunksfadein.properties" " = " false fade_values; then
    echo "  Chunks Fade In: ok"
fi

# ---------- 7. Iris ----------

declare -A iris_values=(
    [enableShaders]=false
)

if set_keys "$CONFIG_DIR/iris.properties" "=" false iris_values; then
    echo "  Iris: shaders desligados"
fi

# ---------- 8. preset atual ----------

printf '%s\n' "$PRESET" > "$SCRIPT_DIR/preset-atual.txt"

echo
echo "Pronto! Preset $PRESET aplicado. Pode abrir o jogo."
exit 0

