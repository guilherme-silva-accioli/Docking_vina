#!/usr/bin/env bash
# ==============================================================================
# check_environment.sh - Diagnóstico pré-voo das dependências do pipeline
# ==============================================================================

ERRORS=0
WARNINGS=0

echo "=========================================================="
echo "    VERIFICAÇÃO DE AMBIENTE — DOCKING VINA"
echo "=========================================================="

# 1. Verificar se está no Conda
if [ -n "${CONDA_DEFAULT_ENV:-}" ]; then
    echo "[OK] Ambiente Conda ativo: ${CONDA_DEFAULT_ENV}"
else
    echo "[AVISO] Nenhum ambiente Conda ativo no momento."
    echo "        Execute: conda activate docking_vina"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "--- Ferramentas Obrigatórias ---"

check_cmd() {
    local cmd="$1"
    local desc="$2"
    if command -v "$cmd" >/dev/null 2>&1; then
        echo "[OK] $desc ($cmd)"
    else
        echo "[FALTANDO] $desc ($cmd não encontrado no PATH)"
        ERRORS=$((ERRORS + 1))
    fi
}

check_cmd "vina" "AutoDock Vina"
check_cmd "obabel" "OpenBabel"
check_cmd "mk_prepare_receptor.py" "Meeko (preparo de receptor)"
check_cmd "mk_prepare_ligand.py" "Meeko (preparo de ligante)"
check_cmd "python3" "Python 3"
check_cmd "curl" "cURL (download RCSB/PubChem)"

# Verificar bibliotecas Python essenciais
if command -v python3 >/dev/null 2>&1; then
    for pkg in rdkit prody; do
        if python3 -c "import ${pkg}" >/dev/null 2>&1; then
            echo "[OK] Biblioteca Python: ${pkg}"
        else
            echo "[FALTANDO] Biblioteca Python '${pkg}' não encontrada"
            ERRORS=$((ERRORS + 1))
        fi
    done
fi

echo ""
echo "--- Ferramentas Opcionais (Recomendadas) ---"

if command -v chimerax >/dev/null 2>&1 || command -v ChimeraX >/dev/null 2>&1; then
    echo "[OK] UCSF ChimeraX (limpeza automática do receptor e extração de ligante nativo)"
else
    echo "[OPCIONAL] UCSF ChimeraX não encontrado (necessário apenas para limpeza automática;"
    echo "           você ainda pode fornecer 'protein_clean.pdb' preparado manualmente)."
    WARNINGS=$((WARNINGS + 1))
fi

if command -v Rscript >/dev/null 2>&1; then
    echo "[OK] R / Rscript (geração do Heatmap multi-alvo em 08_plot_heatmap.sh)"
else
    echo "[OPCIONAL] Rscript não encontrado (necessário apenas para ./scripts/08_plot_heatmap.sh)."
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "=========================================================="
if [ "$ERRORS" -eq 0 ]; then
    echo "[✓] Tudo pronto! Você já pode rodar o pipeline:"
    echo "    ./scripts/run_all.sh EXEMPLO"
    exit 0
else
    echo "[✗] Foram encontrados ${ERRORS} item(ns) obrigatório(s) faltando."
    echo "    Consulte docs/GUIA_INSTALACAO_WSL_CONDA.md ou rode:"
    echo "    conda env create -f environment.yml && conda activate docking_vina"
    exit 1
fi
