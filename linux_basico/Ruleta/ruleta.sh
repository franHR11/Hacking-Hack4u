#!/bin/bash

RESET="\e[0m"

BLUE="\e[38;5;33m"
CYAN="\e[38;5;44m"
GREEN="\e[38;5;71m"
YELLOW="\e[38;5;178m"
ORANGE="\e[38;5;208m"
RED="\e[38;5;203m"
PURPLE="\e[38;5;141m"
GRAY="\e[38;5;250m"

#echo -e "${BLUE}BLUE${RESET}"
#echo -e "${CYAN}CYAN${RESET}"
#echo -e "${GREEN}GREEN${RESET}"
#echo -e "${YELLOW}YELLOW${RESET}"
#echo -e "${ORANGE}ORANGE${RESET}"
#echo -e "${RED}RED${RESET}"
#echo -e "${PURPLE}PURPLE${RESET}"
#echo -e "${GRAY}GRAY${RESET}"

function ctrl_c(){
echo -e "\n\n${ORANGE}[!] Saliendo...${RESET}\n"
tput cnorm; exit 1
}

function helpPanel(){
echo -e "\n${CYAN}[+] Uso $0${RESET}"
echo -e "\t-m)${GREEN} Dinero con el que se desea jugar${RESET}"
echo -e "\t-t)${PURPLE} Tecnica a utilizar${RESET}${GRAY} (martingala/inverseLabrouchere)${RESET}"
exit 1
}

function martingala(){
echo -e "\n[+] Dinero actual ${YELLOW}$money€${RESET}"
echo -n "[+] Cuanto quieres apostar? -> " && read initial_bet
echo -n "[+] A que deseas apostar (par/impar)? " && read par_impar

echo -e "\n[+] Vamos a jugar con una cantidad inicial de ${YELLOW}$initial_bet${RESET} € a ${YELLOW}$par_impar${RESET}"

backup_bet=$initial_bet
play_counter=1
jugadas_mal="[ "

tput civis
while true; do
money=$(($money-$initial_bet))
#echo -e "\n[+] acabas de apostar $initial_bet€ , saldo:${CYAN} $money€${RESET}"
rand_num="$(($RANDOM % 37))"
echo -e "\n Ha salido el numero $rand_num"

if [ ! "$money" -le 0 ]; then
# CASO PAR
if [ "$par_impar" == "par" ]; then
if [ "$((rand_num %2))" -eq 0 ]; then
# ZERO
if [ "$rand_num" -eq 0 ]; then
#echo -e "\n${RED}[+] Ha salido el 0, por tanto perdiste${RESET}"
initial_bet=$(($initial_bet*2))
jugadas_mal+="$rand_num "
else
# PAR
#echo -e "\n${GREEN}[+]${RESET} El numero es par, has ganado!"
reward=$(($initial_bet*2))
#echo "[+] Ganas un total de $reward€"
money=$(($money+$reward))
#echo "[$] nuevo saldo $money€"
initial_bet=$backup_bet
jugadas_mal=""
fi
else
# IMPAR
#echo -e "\n${ORANGE}[+]${RESET} Numero impar, pierdes!"
initial_bet=$(($initial_bet*2))
#echo -e "[+] nuevo saldo $money€"
jugadas_mal+="$rand_num "

fi
# CASO IMPAR
elif [ "$par_impar" == "impar" ]; then
if [ "$((rand_num %2))" -eq 0 ]; then
# ZERO
if [ "$rand_num" -eq 0 ]; then
#echo -e "\n${RED}[+] Ha salido el 0, por tanto perdiste${RESET}"
initial_bet=$(($initial_bet*2))
jugadas_mal+="$rand_num "
else
# PAR
#echo -e "\n${GREEN}[+]${RESET} El numero es impar, has ganado!"
reward=$(($initial_bet*2))
#echo "[+] Ganas un total de $reward€"
money=$(($money+$reward))
#echo "[$] nuevo saldo $money€"
initial_bet=$backup_bet
jugadas_mal=""
fi
else
# PAR
#echo -e "\n${ORANGE}[+]${RESET} Numero par, pierdes!"
initial_bet=$(($initial_bet*2))
#echo -e "[+] nuevo saldo $money€"
jugadas_mal+="$rand_num "

fi
else
echo -e "\n[!] tu opciones no es par/impar"
exit 0

fi
else
# NO DINERO
echo -e "\n${RED}[!] Fondos insuficientes :(${RESET}"
echo -e "[+] Han habido un total de $play_counter jugadas"
echo -e "\n[n] Jugadas Malas:"
echo -e "${CYAN}$jugadas_mal${RESET}"
tput cnorm; exit 0

fi
let play_counter+=1
done

tput cnorm
}

function inverseL(){

echo -e "\n[+] Dinero actual ${YELLOW}$money€${RESET}"
#echo -n "[+] Cuanto quieres apostar? -> " && read initial_bet
echo -n "[+] A que deseas apostar (par/impar)? " && read par_impar

declare -a my_seq=(1 2 3 4)

echo -e "\n[+] Comenzamos con la secuencia ${YELLOW}[${my_seq[@]}]${RESET}" #[@] all elements

bet=$((${my_seq[0]} + ${my_seq[-1]})) # first time 1 + 4 -> 5
# money=$(($money - $bet)) # restando apuesta a saldo

# retirar primer y ultimo elemento de 'my_seq'
# unset my_seq[0]
# unset my_seq[-1]

# my_seq=(${my_seq[@]})

# echo -e "\n[+] Invertimos ${CYAN}$bet€${RESET}"
# echo -e "\n[+] Saldo: ${CYAN}$money€${RESET}"
jugadas_totales=0
bet_to_renew=$(($money+50))

tput civis

while true; do
let jugadas_totales+=1
rand_num="$(($RANDOM % 37))"
money=$(($money - $bet)) # restando apuesta a saldo
if [ ! "$money" -lt 0 ]; then
#if [ "$money" -gt $bet_to_renew ]; then
#echo -e "\n${PURPLE}[+] Se ha superado el tope establecido por $bet_to_renew${RESET} "
#bet_to_renew=$(($bet_to_renew + 50))
#echo -e "\n${ORANGE}[!] El tope se ha establecido en $bet_to_renew${RESET}"
#my_seq=(1 2 3 4)
#bet=$((${my_seq[0]} + ${my_seq[-1]}))
#echo -e "\n[+] La secuencia ha sido reestrablecida a: ${my_seq[@]}"
#fi
#money=$(($money - $bet)) # restando apuesta a saldo
echo -e "\n[+] Invertimos ${CYAN}$bet€${RESET}"
echo -e "\n[+] Saldo: ${CYAN}$money€${RESET}"
echo -e "\n[+] Ha salido el numero ${YELLOW}$rand_num${RESET}"

if [ "$par_impar" == "par" ]; then
	[ "$((rand_num % 2))" -eq 0 ] && [ "$rand_num" -ne 0 ] && win=1 || win=0
elif [ "$par_impar" == "impar" ]; then
	[ "$((rand_num % 2))" -eq 1 ] && win=1 || win=0
else
	tput cnorm
	echo -e "\n${RED}[!] Tu opcion no es par/impar${RESET}"
	exit 1
fi

if [ "$win" -eq 1 ]; then
	reward=$(($bet * 2))
	money=$(($money + $reward))
	echo -e "${GREEN}[+] Has ganado $reward€${RESET}"
	echo -e "[+] Saldo: ${CYAN}$money€${RESET}"
	my_seq+=($bet)
	my_seq=(${my_seq[@]})
else
	echo -e "${RED}[!] Has perdido${RESET}"
	echo -e "[+] Saldo: ${CYAN}$money€${RESET}"
	# retirar primer y ultimo elemento (o el unico que quede)
	if [ "${#my_seq[@]}" -gt 1 ]; then
		unset my_seq[0]
		unset my_seq[-1]
	else
		my_seq=()
	fi
	my_seq=(${my_seq[@]})
fi

# renovar secuencia si se supera el tope o se queda vacia
if [ "$money" -gt "$bet_to_renew" ]; then
	echo -e "${PURPLE}[+] Tope $bet_to_renew€ superado, reiniciando secuencia${RESET}"
	bet_to_renew=$(($bet_to_renew + 50))
	my_seq=(1 2 3 4)
elif [ "${#my_seq[@]}" -eq 0 ]; then
	echo -e "${ORANGE}[!] Secuencia agotada, reiniciando${RESET}"
	my_seq=(1 2 3 4)
fi

if [ "${#my_seq[@]}" -gt 1 ]; then
	bet=$((${my_seq[0]} + ${my_seq[-1]}))
else
	bet=${my_seq[0]}
fi

echo -e "[+] Secuencia: ${YELLOW}[${my_seq[@]}]${RESET}"

if [ "$money" -le 0 ]; then
	echo -e "\n${RED}[!] Te has quedado sin dinero${RESET}"
	echo -e "[+] Total de jugadas: $jugadas_totales"
	tput cnorm; exit 0
fi

# no apostar mas de lo que hay
if [ "$bet" -gt "$money" ]; then
	bet=$money
fi
else
	echo -e "\n${RED}[!] Fondos insuficientes :(${RESET}"
	echo -e "[+] Total de jugadas: $jugadas_totales"
	tput cnorm; exit 0
fi
done

tput cnorm
}

trap ctrl_c INT

while getopts "m:t:h" arg; do
	case $arg in
		m) money=$OPTARG;;
		t) technique=$OPTARG;;
		h) helpPanel;;
		*) helpPanel;;
	esac
done

if [ "$money" ] && [ "$technique" ]; then
	if ! [[ "$money" =~ ^[0-9]+$ ]] || [ "$money" -le 0 ]; then
		echo -e "\n${RED}[!] El dinero debe ser un entero positivo${RESET}"
		exit 1
	fi
	if [ "$technique" == "martingala" ]; then
		martingala
	elif [ "$technique" == "inverseLabrouchere" ]; then
		inverseL
	else
		echo -e "\n${RED}[!] La tecnica introducida no existe${RESET}"
		helpPanel
	fi
else
	helpPanel
fi
