#!/usr/bin/env bash
export KBUILD_BUILD_USER="Epifairs"
export KBUILD_BUILD_HOST="Custom"
DATE=$(date +"%Y%m%d-%H%M")
KERNEL_NAME="kowalski-UV-$DATE"

KERNEL_PATH="$PWD"
CLANG_PATH="$HOME/kernel/clang-proton"
AK_PATH="$HOME/kernel/AnyKernel3"

export ARCH=arm64
export SUBARCH=arm64
export PATH="$CLANG_PATH/bin:$PATH"
export USE_CCACHE=1

make O=out kowalski_custom_defconfig

make -j20 O=out \
  CC="ccache clang" \
  AR=llvm-ar \
  NM=llvm-nm \
  OBJCOPY=llvm-objcopy \
  OBJDUMP=llvm-objdump \
  STRIP=llvm-strip \
  CROSS_COMPILE=aarch64-linux-gnu- \
  CROSS_COMPILE_ARM32=arm-linux-gnueabi-

if [ ! -f "$KERNEL_PATH/out/arch/arm64/boot/Image.gz-dtb" ]; then
  echo "ERROR: Image.gz-dtb not found!"
  exit 1
fi

rm -f "$AK_PATH/Image.gz-dtb" "$AK_PATH"/*.zip
cp "$KERNEL_PATH/anykernel.sh" "$AK_PATH/"
cp "$KERNEL_PATH/out/arch/arm64/boot/Image.gz-dtb" "$AK_PATH/"

cd "$AK_PATH"
zip -r9 "$KERNEL_PATH/out/$KERNEL_NAME.zip" * -x .git README.md *placeholder
cd "$KERNEL_PATH"

echo "DONE: out/$KERNEL_NAME.zip"
