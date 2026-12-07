#!/bin/bash


# Colours
greenColour="\\e[0;32m\\033[1m"
endColour="\\033[0m\\e[0m"
redColour="\\e[0;31m\\033[1m"
blueColour="\\e[0;34m\\033[1m"
yellowColour="\\e[0;33m\\033[1m"
purpleColour="\\e[0;35m\\033[1m"
turquoiseColour="\\e[0;36m\\033[1m"
grayColour="\\e[0;37m\\033[1m"


function ctrl_c() {
    echo -e "${redColour}[!] Saliendo...${endColour}"
    tput cnorm && exit 1
}

trap ctrl_c INT


#Variables
main_url="https://htbmachines.github.io/bundle.js"


function helpPanel() {
    echo -e "\n${yellowColour}[+] Uso:${endColour}"
    echo -e "\t $purpleColour-u${yellowColour}${grayColour} Descargar archivos o actualizar archivos${endColour}"
    echo -e "\t $purpleColour-m${yellowColour}${grayColour} Nombre de la máquina${endColour}"
    echo -e "\t $purpleColour-i${yellowColour}${grayColour} Buscar por direccion IP${endColour}"
    echo -e "\t $purpleColour-y${yellowColour}${grayColour} Obtener enlace de la máquina en youtube${endColour}"
    echo -e "\t $purpleColour-d${yellowColour}${grayColour} Obtener dificultad de la máquina${endColour}"
    echo -e "\t $purpleColour-o${yellowColour}${grayColour} Obtener sistemas operativos de la máquina${endColour}"
    echo -e "\t $purpleColour-a${yellowColour}${grayColour} Filtrar por dificultad y sistema operativo${endColour}"
    echo -e "\t $purpleColour-s${yellowColour}${grayColour} Buscar por Skill${endColour}"
    echo -e "\t $purpleColour-h${yellowColour}${grayColour} Ayuda\n${endColour}"
    exit 0
}

function updateFile() {
if [ ! -f "bundle.js" ]; then
    echo -e "${yellowColour}[+] Descargando archivo...${endColour}"
    curl --silent $main_url > bundle.js
    js-beautify bundle.js | sponge bundle.js
    echo -e "${yellowColour}[+] Archivo descargado${endColour}"
else
tput civis
    echo -e "${yellowColour}[+] Comprobando actualizaciones...${endColour}"
    curl --silent $main_url > bundle_temp.js
    js-beautify bundle_temp.js | sponge bundle_temp.js
    md5sum_temp_value=$(md5sum bundle_temp.js | awk '{print $1}')
    md5sum_original_value=$(md5sum bundle.js | awk '{print $1}')
    echo -e "${grayColour}    md5 descargado: $md5sum_temp_value${endColour}"
    echo -e "${grayColour}    md5 local:      $md5sum_original_value${endColour}"
    if [ "$md5sum_temp_value" == "$md5sum_original_value" ]; then
        echo -e "${yellowColour}[+] No hay actualizaciones${endColour}"
        rm bundle_temp.js
    else
        echo -e "${yellowColour}[+] Archivo actualizado${endColour}"
        mv bundle_temp.js bundle.js
    fi
    tput cnorm
fi
}

#buscar máquina en el archivo bundle.js

function searchMachine() {
   machineName=$1
   machineChecker=$(cat bundle.js | awk "/name: \"$machineName\"/,/resuelta: /" | grep -vE "id:|sku|resuelta" | tr -d '"' | sed 's/,//g')
   if [ "$machineChecker" ]; then
        echo -e "${yellowColour}[+] Listando las propiedades de la máquina:${endColour} ${purpleColour}$machineName${endColour}"
        k=$(echo -e "$blueColour"); v=$(echo -e "$grayColour"); d=$(echo -e "$greenColour"); e=$(echo -e "$endColour")
        echo "$machineChecker" | sed -E "s/^( *descripcion:)(.*)/$k\1$e$d\2$e/; t; s/^( *[A-Za-z]+:)(.*)/$k\1$e$v\2$e/"
    else
        echo -e "${redColour}[!] Máquina no encontrada${endColour}"
   fi
}


function searchMachineByIp() {
    ipAddress=$1
    machineName=$(grep -B4 "ip: \"$ipAddress\"" bundle.js | grep 'name:' | awk '{print $2}' | tr -d '",')
    if [ "$machineName" ]; then
        searchMachine "$machineName"
    else
        echo -e "${redColour}[!] Máquina no encontrada${endColour}"
    fi
}

function getMachineLink() {
    machineName=$1
    if [ "$machineName" ]; then
    echo -e "${yellowColour}[+] Obteniendo enlace de la máquina:${endColour} ${purpleColour}$machineName${endColour}"
        awk "/name: \"$machineName\"/,/resuelta: /" bundle.js | grep 'youtube:' | awk '{print $2}' | tr -d '",'
    else
        echo -e "${redColour}[!] Máquina no encontrada${endColour}"
    fi
}



function getMachineYoutubeLink() {
    machineName=$1
    machineYoutubeLink=$(awk "/name: \"$machineName\"/,/resuelta: /" bundle.js | grep 'youtube:' | awk '{print $2}' | tr -d '",')
    if [ "$machineYoutubeLink" ]; then
        echo -e "${yellowColour}[+] Enlace de la máquina en youtube:${endColour} ${purpleColour}$machineYoutubeLink${endColour}"
        xdg-open "$machineYoutubeLink"
    else
        echo -e "${redColour}[!] No se encontró enlace de la máquina en youtube${endColour}"
    fi
}

function getDifficulty() {
    difficulty=$(echo "$1" | tr 'A-Z' 'a-z' | sed 'y/áéíóú/aeiou/')
    machineList=$(awk -v d="$difficulty" '
        /^ *name: "/ {n=$0; sub(/.*name: "/,"",n); sub(/".*/,"",n)}
        /^ *dificultad: "/ {v=tolower($2); gsub(/[",]/,"",v); gsub(/á/,"a",v); gsub(/í/,"i",v); if (v==d) print n}' bundle.js)
    if [ "$machineList" ]; then
        echo -e "${yellowColour}[+] Máquinas de dificultad${endColour} ${purpleColour}$1${endColour}${yellowColour}:${endColour}\n"
        echo "$machineList" | column
    else
        echo -e "${redColour}[!] Dificultad no válida. Usa: Fácil, Media, Difícil o Insane${endColour}"
    fi
}


function getDificultiAndOperatingSystems() {
    difficulty=$(echo "$1" | tr 'A-Z' 'a-z' | sed 'y/áéíóú/aeiou/')
    operatingSystems=$(echo "$2" | tr 'A-Z' 'a-z')
    machineList=$(awk -v d="$difficulty" -v o="$operatingSystems" '
        /^ *name: "/ {n=$0; sub(/.*name: "/,"",n); sub(/".*/,"",n)}
        /^ *so: "/ {s=tolower($2); gsub(/[",]/,"",s)}
        /^ *dificultad: "/ {v=tolower($2); gsub(/[",]/,"",v); gsub(/á/,"a",v); gsub(/í/,"i",v); if (v==d && s==o) print n}' bundle.js)
    if [ "$machineList" ]; then
        echo -e "${yellowColour}[+] Máquinas con dificultad${endColour} ${purpleColour}$1${endColour}${yellowColour} y sistema operativo${endColour} ${purpleColour}$2${endColour}${yellowColour}:${endColour}\n"
        echo "$machineList" | column
    else
        echo -e "${redColour}[!] Dificultad o sistema operativo no válido. Usa: Fácil, Media, Difícil o Insane y Linux o Windows${endColour}"
    fi
}

function getSkill() {
    skill=$(echo "$1" | tr 'A-Z' 'a-z')
    machineList=$(awk -v s="$skill" '
        /^ *name: "/ {n=$0; sub(/.*name: "/,"",n); sub(/".*/,"",n)}
        /^ *skills: "/ {if (index(tolower($0), s)) print n}' bundle.js)
    if [ "$machineList" ]; then
        echo -e "${yellowColour}[+] Máquinas con skill${endColour} ${purpleColour}$1${endColour}${yellowColour}:${endColour}\n"
        echo "$machineList" | column
    else
        echo -e "${redColour}[!] No se encontraron máquinas con esa skill${endColour}"
    fi
}

#IndicadoreshelpPanel


trap ctrl_c INT
declare -i parameter_counter=0
while getopts "m:ui:y:d:o:a:s:h" arg; do
    case $arg in
        m) machineName=$OPTARG; let parameter_counter+=1;;
        u) userName=$OPTARG; let parameter_counter+=2;;
        i) ipAddress=$OPTARG; let parameter_counter+=3;;
        y) machineLink=$OPTARG; let parameter_counter+=4;;
        d) machineDifficulty=$OPTARG; let parameter_counter+=5;;
        o) machineOperatingSystems=$OPTARG; let parameter_counter+=6;;
        a) machineDifficulty=$OPTARG; machineOperatingSystems=${!OPTIND}; let OPTIND+=1; let parameter_counter+=11;;
        s) machineSkill=$OPTARG; let parameter_counter+=12;;
        h) ;;
    esac
done



if [ $parameter_counter -eq 1 ]; then
    searchMachine $machineName
elif [ $parameter_counter -eq 2 ]; then
    updateFile 
elif [ $parameter_counter -eq 3 ]; then
    searchMachineByIp $ipAddress
elif [ $parameter_counter -eq 4 ]; then
    getMachineYoutubeLink $machineLink
elif [ $parameter_counter -eq 5 ]; then
    getDifficulty $machineDifficulty
elif [ $parameter_counter -eq 6 ]; then
    getMachineOperatingSystems $machineOperatingSystems
elif [ $parameter_counter -eq 11 ]; then
    getDificultiAndOperatingSystems "$machineDifficulty" "$machineOperatingSystems"
elif [ $parameter_counter -eq 12 ]; then
    getSkill $machineSkill
else
    helpPanel
fi 