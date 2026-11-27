# Guia de Instalação (WSL + Conda)

Checklist rápido de instalação única no Windows.

## 1. Instalar WSL e Ubuntu (PowerShell como Administrador)

```powershell
wsl --install
```

Reinicie o computador e crie seu usuário/senha quando a janela do Ubuntu abrir.

## 2. Instalar utilitários no Ubuntu

```bash
sudo apt update && sudo apt install -y git curl wget dos2unix
```

## 3. Instalar Miniconda

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda.sh
bash ~/miniconda.sh -b -p ~/miniconda3
~/miniconda3/bin/conda init bash
source ~/.bashrc
```

## 4. Clonar projeto e criar ambiente Conda

```bash
cd ~
git clone https://github.com/guilherme-silva-accioli/Docking_vina.git
cd Docking_vina
conda env create -f environment.yml
conda activate docking_vina
chmod +x scripts/*.sh scripts/*.py
./scripts/check_environment.sh
```

## 5. Rodar um novo estudo (3 passos)

```bash
cp configs/template.env configs/MEU_ALVO.env
# Edite TARGET, PDB_ID, NATIVE_LIG e coloque seus InChIKeys em inputs/inchikeys/MEU_ALVO.txt
./scripts/run_all.sh MEU_ALVO
```

## 6. Erros comuns

| Erro | Solução |
| :--- | :--- |
| `vina: command not found` | `conda activate docking_vina` |
| `Permission denied` | `chmod +x scripts/*.sh scripts/*.py` |
| Erro com `\r` (arquivo editado no Windows) | `dos2unix configs/*.env inputs/inchikeys/*.txt` |
