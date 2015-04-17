#!/bin/sh

NCOLS="80"

cat << "xxEOFxx"
```
xxEOFxx

groff -r LL=${NCOLS}n -r LT=${NCOLS}n -Tlatin1 -man ../s3backer/s3backer.1 | sed -r -e 's/.\x08(.)/\1/g' -e 's/[[0-9]+m//g' 

cat << "xxEOFxx"
```
xxEOFxx
