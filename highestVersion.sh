#!/bin/sh

varTmpString=$( tr -dc A-Za-z0-9 </dev/urandom | head -c 30 )
$( curl --silent $1 > /tmp/$varTmpString )
varVersions=$( cat /tmp/$varTmpString | grep -o 'href="linux.*xz"' | cut -d\" -f2 )
rm /tmp/$varTmpString

varHighestVersion="linux-0.0.tar.xz"
varMaxFieldCountInVersions=""
x="1"

# $1 data itself. $2 target field
# Ex. getField linux-1.2.9.tar.xz 1
# Will return 1, 2 2, 3 9
getField() {
  if [[ $( echo $1 | sed 's/linux-//' | sed 's/.tar.xz//' | cut -d\. -f$2 ) == "" && $2 -le $varMaxFieldCountInVersions ]]; then
    echo "0"
  else
    echo $( echo $1 | sed 's/linux-//' | sed 's/.tar.xz//' | cut -d\. -f$2 )
  fi
}

# Get max versionstring length
for i in $varVersions; do
  if [[ $varMaxFieldCountInVersions -lt $( echo $i | sed 's/linux-//' | sed 's/.tar.xz//' | awk -F. '{print NF}' ) ]]; then
    varMaxFieldCountInVersions="$( echo $i | sed 's/linux-//' | sed 's/.tar.xz//' | awk -F. '{print NF}' )"
  fi
done

# Iterate over list of versions
for i in $varVersions; do
  # Iterate over individual version values
  while [[ x -le $varMaxFieldCountInVersions ]]; do
    # If current position in memory is a wildcard
    if [[ $( getField $varHighestVersion $x ) == "x" ]]; then
      break
    fi
    # If current version value is a vildcard
    if [[ $( getField $i $x ) == "x" ]]; then
      varHighestVersion="$i"
      break
    fi
    # If if current version value is higher
    if [[ $( getField $i $x ) -gt $( getField $varHighestVersion $x ) ]]; then
      varHighestVersion="$i"
      break
    fi
    ((x++))
  done
  x="1"
done

echo $varHighestVersion
