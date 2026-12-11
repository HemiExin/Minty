#!/bin/bash

boards=("pintycard" "pirto_ii_default" "pirto_ii_duo" "pirto_ii_sd" "pirto")

board=$1
if [[ ! " ${boards[*]} " =~ " ${board} " ]]; then
   echo "E: board ${board} not available"
   echo "valid boards: ${boards[@]}"
   exit
fi

cmake -B build/$board/debug -DPICO_BOARD=$board -DCMAKE_BUILD_TYPE=Debug
make -j -C build/$board/debug

cmake -B build/$board/release -DPICO_BOARD=$board -DCMAKE_BUILD_TYPE=Release
make -j -C build/$board/release

# Compilazione variante ECS + Intellivoice per PintyCard
if [[ "${board}" == "pintycard" ]]; then
   cmake -B build/$board/release_ecs_iv -DPICO_BOARD=$board -DCMAKE_BUILD_TYPE=Release -DCONFIG_ECS_AUDIO=ON -DCONFIG_INTELLIVOICE=ON
   make -j -C build/$board/release_ecs_iv

   mkdir -p build/$board/final
   cp build/$board/release/Minty*.uf2 build/$board/final/Minty_pintycard.uf2
   cp build/$board/release/Minty*.bin build/$board/final/Minty_pintycard.bin
   cp build/$board/release_ecs_iv/Minty*.uf2 build/$board/final/Minty_pintycard_ecs_iv.uf2
   cp build/$board/release_ecs_iv/Minty*.bin build/$board/final/Minty_pintycard_ecs_iv.bin
fi