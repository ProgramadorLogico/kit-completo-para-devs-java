#!/usr/bin/env bash

# Para se ocorrer erros
set -e

# Variáveis
classe=""
configDir=".project-config"
pacote=""

# ===== Carregamento de arquivo =====
# Verifica se a pasta de configuração (.project-config) existe, se existir ele atribui os valores devidos a suas variáveis
if [[ -d "$configDir" ]]; then

	if [[ test -f "/$configDir/classe.txt" ]]; then
		classe=$(cat "configDir/classe.txt")
	else
		echo "O arquivo $configDir/classe.txt não foi encontrado"
		read -p "Digite o nome da classe principal: " classe
	fi

	if [[ test -f "/$configDir/pacote.txt" ]]; then
		pacote=$(cat "configDir/pacote.txt")
	else
		echo "O arquivo $configDir/pacote.txt não foi encontrado"
		read -p "Digite o pacote [Vazio para continuar sem pacote]: " pacote 
	fi
	
else
	echo "O arquivo $configDir/classe.txt não foi encontrado"
    read -p "Digite o nome da classe principal: " classe
	echo "O arquivo $configDir/pacote.txt não foi encontrado"
	read -p "Digite o pacote [Vazio para continuar sem pacote]: " pacote 
    
	mkdir "$configDir" 
	echo "$classe" > "$configDir/classe.txt"
	echo "$pacote" > "$configDir/pacote.txt"
fi

if [[ -d bin ]]; then
	rm -rf bin
	mkdir bin
else
	mkdir bin
fi

find src -name "*.java" | xargs javac -d bin
echo ""
java -cp bin "$pacote$classe"
echo ""
read -p "Pressione ENTER para finalizar..."
