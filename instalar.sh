#!/usr/bin/env bash

# ===== Variáveis =====
# Declara a variável destinoDir e aliasCreateProject

destinoDir=".kit-completo-para-devs-java"
aliasCreateProject="alias createProject='~/$destinoDir/create-project.sh'"

# ===== Instalação =====
# Manda uma mensagem indicando o inicio na instalação, vai para o diretório do usuário e então verifica se a pasta de destino existe,
# se existir, ele pede se deseja substituir a pasta, se sim, ele substitui e continua, senão, cancela a instalação, então ele cria a
# a pasta de destino, entra e baixa os arquivos importantes, então dá permissão de execução a um deles e volta para a pasta do usuário,
# verifica se o alias para o createProject já existe no .bashrc, se existir ele continua sem substituir, senão ele cria a linha, então
# o .bashrc é atualizado, o programa espera o usuário apertar enter e então limpa a tela.

echo "Iniciando a instalação do Kit completo para devs Java"
cd

if [[ -d "$destinoDir" ]]; then
	read -p "A pasta que o programa precisa já existe, deseja substituir a pasta que existe pela pasta do programa? [ s / n ] " opcao
	if [[ "$opcao" = "s" ]]; then
		printf "Removendo diretório antigo de destino... "
		rm -rf "$destinoDir"
		echo "[SUCESSO]"
	else
		echo "Cancelando a instalação"
		exit 1
	fi
fi

printf "Criando a pasta de destino... "
mkdir "$destinoDir"
cd "$destinoDir"
echo "[SUCESSO]"
printf "Baixando dados... "
curl -L -s -o "create-project.sh" "https://github.com/ProgramadorLogico/kit-completo-para-devs-java/raw/refs/heads/main/src/create-project.sh"
curl -L -s -o "builder.sh" "https://github.com/ProgramadorLogico/kit-completo-para-devs-java/raw/refs/heads/main/src/builder.sh"
chmod +x "create-project.sh"
cd
echo "[SUCESSO]"

printf "Atualizando o .bashrc... "
if ! grep -qxF "$aliasCreateProject" "$HOME/.bashrc" 2>/dev/null; then
    printf '%s\n' "$aliasCreateProject" >> "$HOME/.bashrc"
fi

source ".bashrc"
echo "[SUCESSO]"

echo "O processo de instalação foi finalizado com sucesso, leia a documentação pós instalação para verificar o que fazer após instalar"
read -p "Pressione ENTER para finalizar... "
clear
