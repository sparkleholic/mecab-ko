#!/bin/sh

DIR="shiin t9 latin katakana autolink chartype ngram"

for dir in $DIR
do
   (cd $dir;
   ../../../build/src/mecab-dict-index -f euc-jp -c euc-jp;
   ../../../build/src/mecab -r /dev/null -d . test > test.out;
   diff -b test.gld test.out;
   if [ "$?" != "0" ]
   then
     echo "runtests faild in $dir"
     exit -1
   fi;
   rm -f *.bin *.dic test.out)
done

exit 0
