#!/bin/sh
varTmpString=$( tr -dc A-Za-z0-9 </dev/urandom | head -c 30 )

$( curl --silent $1 > /tmp/$varTmpString )

varData=$( cat /tmp/$varTmpString | grep -o 'href="v.*">' | sed 's/href="//;s/\/">//')
varHighestVersion="v0.0"

# $1 data itself. $2 target field
# Ex. getField v0.1 major
# Will return 0, minor 1
getField () {
  case $2 in
    major)
    tField="1"
    ;;
    minor)
    tField="2"
    ;;
    *)
      echo "Incorrect target"
      exit 1
    ;;
  esac

  echo $(echo $1 | sed 's/v//' | cut -d. -f$tField)
}

#IFS=" "
for i in $varData; do
  if [[ $( getField $i "major" ) -ge $(getField $varHighestVersion "major") ]]; then
      if [[ $( getField $i "major" ) -gt $(getField $varHighestVersion "major") ]]; then
      varHighestVersion="$i"
      fi
      if [[ $(getField $varHighestVersion "minor") != "x" ]]; then
        if [[ $( getField $i "minor" ) == "x" ||  $( getField $i "minor" ) -gt $(getField $varHighestVersion "minor") ]]; then
          varHighestVersion="$i"
        fi
      fi
  fi
done
rm /tmp/$varTmpString

echo $varHighestVersion