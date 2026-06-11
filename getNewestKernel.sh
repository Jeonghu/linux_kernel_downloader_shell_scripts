#!/bin/sh

varTargetUrl="https://cdn.kernel.org/pub/linux/kernel/"

varGeneration=$( ./highestMajor.sh $varTargetUrl )
varNewestKernel=$( ./highestVersion.sh "$varTargetUrl/$varGeneration/" )
echo "Newest kernel: " $varNewestKernel
echo "Signature: " $(echo $varNewestKernel | sed 's/.xz/.sign/' )
echo
echo "Downloading the kernel"
curl --insecure --output $varNewestKernel "$varTargetUrl/$varGeneration/$varNewestKernel"
echo
echo "Downloading kernel signature"
varSignatureName=$( echo $varNewestKernel | sed 's/.xz/.sign/' )
curl --insecure --output $varSignatureName "$varTargetUrl/$varGeneration/$varSignatureName"