#!/usr/bin/env bash
set -e

classe=""
configDir=".project-config"
pacote=""

if [[ -d "$configDir" ]]; then
	if [[ -f "$configDir/classe.txt" ]]; then
		classe=$(cat "$configDir/classe.txt")
	else
		echo "O arquivo $configDir/classe.txt não foi encontrado"
		read -p "Digite o nome da classe principal: " classe
	fi

	if [[ -f "$configDir/pacote.txt" ]]; then
		pacote=$(cat "$configDir/pacote.txt")
	else
		echo "O arquivo $configDir/pacote.txt não foi encontrado"
		read -p "Digite o pacote [Vazio para continuar sem pacote]: " pacote
	fi
else
	echo "Pasta $configDir não encontrada. Criando configuração inicial..."
	read -p "Digite o nome da classe principal: " classe
	read -p "Digite o pacote [Vazio para continuar sem pacote]: " pacote

	mkdir -p "$configDir"
	printf '%s\n' "$classe" > "$configDir/classe.txt"
	printf '%s\n' "$pacote" > "$configDir/pacote.txt"
fi

rm -rf bin
mkdir -p bin

arquivos_java=$(find src -type f -name "*.java")
if [[ -z "$arquivos_java" ]]; then
	echo "Nenhum arquivo .java encontrado em src/"
	exit 1
fi

printf '%s\n' "$arquivos_java" | xargs javac -d bin

echo ""
if [[ -n "$pacote" ]]; then
	java -cp bin "$pacote.$classe"
else
	java -cp bin "$classe"
fi

echo ""
echo "===== Informações ====="
echo ""
echo "Pacote: $pacote"
echo "Classe: $classe"
echo ""
read -p "Pressione ENTER para finalizar..."
