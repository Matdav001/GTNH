mkdir -p ./gtnh-server-files ./mc-data/serverutilities

if [ ! -f ./gtnh-server-files/gtnh-2.9.2.zip ]; then
	wget -O ./gtnh-server-files/gtnh-2.9.2.zip https://downloads.gtnewhorizons.com/ServerPacks/GT_New_Horizons_2.9.2_Server_Java_17-26.zip
fi

cp ./gtnh-server-files/mods/configs/serverutilities.cfg ./mc-data/serverutilities/serverutilities.cfg
