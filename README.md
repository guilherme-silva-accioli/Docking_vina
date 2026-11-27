# Docking_vina

Pipeline automatizado de docking molecular (**AutoDock Vina**, **Meeko**, **OpenBabel**, **RDKit** e **R**).  
Detalhes científicos do método: [docs/EXPLICACAO_METODO.md](docs/EXPLICACAO_METODO.md)

---

## ⚡ Setup Rápido (1x só)

No Windows, instale o Ubuntu via PowerShell (Administrador): `wsl --install`  
Guia completo para iniciantes: [docs/GUIA_INSTALACAO_WSL_CONDA.md](docs/GUIA_INSTALACAO_WSL_CONDA.md)

```bash
git clone https://github.com/guilherme-silva-accioli/Docking_vina.git
cd Docking_vina
conda env create -f environment.yml
conda activate docking_vina
chmod +x scripts/*.sh scripts/*.py
./scripts/check_environment.sh
```

---

## 🚀 Como Rodar (3 Passos)

### 1. Copie o template
```bash
cp configs/template.env configs/MEU_ALVO.env
```

### 2. Preencha os campos principais em `configs/MEU_ALVO.env`

| Variável | O que colocar | Exemplo |
| :--- | :--- | :--- |
| `TARGET` | Nome do projeto (sem espaços) | `"EGFR"` |
| `PDB_ID` | Código de 4 letras no RCSB PDB | `"1M17"` |
| `NATIVE_LIG` | Ligante nativo (3 letras) ou `""` para **Blind Docking** | `"AQ4"` ou `""` |
| `HUB_INCHIKEYS_DIR` | Pasta com os arquivos `.txt` de ligantes | `"./inputs/inchikeys"` |

Adicione seus **InChIKeys** (1 por linha) em `inputs/inchikeys/MEU_ALVO.txt` *(ou teste direto com [inputs/inchikeys/EXEMPLO.txt](inputs/inchikeys/EXEMPLO.txt))*.

### 3. Execute
```bash
conda activate docking_vina
./scripts/run_all.sh MEU_ALVO
```

---

## 🔄 Fluxo

```mermaid
flowchart LR
    A[".env + InChIKeys"] --> B["RCSB PDB"]
    B --> C["Receptor PDBQT (Meeko)"]
    C --> D["Redocking / Blind Box"]
    A --> E["PubChem 3D"]
    E --> F["Ligantes PDBQT (pH 7.4)"]
    D --> G["AutoDock Vina"]
    F --> G
    G --> H["CSV + Poses + Heatmap"]
```

---

## 📂 Resultados

| Saída | Caminho |
| :--- | :--- |
| Ranking de afinidade ($\text{kcal/mol}$) | `targets/<ALVO>/results/summary/docking_affinities.csv` |
| Poses 3D (PyMOL / ChimeraX) | `targets/<ALVO>/results/poses/*_out.pdbqt` |
| Validação Redocking (RMSD) | `targets/<ALVO>/redocking/results/` |
| Heatmap multi-alvo (R) | `./scripts/08_plot_heatmap.sh` $\rightarrow$ `analysis/heatmap/heatmap_docking.png` |

> Quanto **mais negativo** o valor em $\text{kcal/mol}$, maior a afinidade prevista.

---

## 🛠️ Erros Comuns

| Erro | Solução |
| :--- | :--- |
| `vina: command not found` | `conda activate docking_vina` |
| `Permission denied` | `chmod +x scripts/*.sh scripts/*.py` |
| Erro com `\r` (editado no Windows) | `dos2unix configs/*.env inputs/inchikeys/*.txt` |
