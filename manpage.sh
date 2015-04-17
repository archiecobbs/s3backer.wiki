#!/bin/sh

cat << "xxEOFxx"
{{{
xxEOFxx

groff -r LL=80n -r LT=80n -Tlatin1 -man ../trunk/s3backer.1 | sed -r -e 's/.\x08(.)/\1/g' -e 's/[[0-9]+m//g' 

cat << "xxEOFxx"
}}}
xxEOFxx
