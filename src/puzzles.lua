-- puzzles.lua

puzzle_texts = {
  [[
5 danfeng
......
...aaa
.....b
....cb
....cd
$$..cd
]],
  [[
5 altais
....$.
....$.
.aaaa.
......
..bc..
..bcdd
]],
  [[
6 lerna
.abbc.
.ad.ce
..df.e
..df.e
..df.e
$$df.e
]],
  [[
6 castor
..$aa.
..$.bc
....bc
....bc
....bc
ddd.bc
]],
  [[
7 zaurak
...aab
c...db
c$$.de
..f..e
..fggg
......
]],
  [[
7 tianhun
.$.a..
b$.a..
bcca..
b.....
b.....
bddd..
]],
  [[
8 khiba
..aabb
.....c
.....c
..dd.e
...fge
$$.fge
]],
  [[
8 ninnisig
..aa$.
...b$.
...b..
cccb..
d.eee.
dffgg.
]],
  [[
9 gudja
aabb..
cd..ee
cdffff
ggg.hi
$$..hi
.....i
]],
  [[
9 seginus
.aaa$.
....$.
...bcc
d..bee
d.fff.
dgghh.
]],
  [[
10 biham
..a...
bca..d
bcaeed
...fgd
...fgd
.$$fgd
]],
  [[
10 alphecca
.a$bcc
.a$bd.
e..bd.
e..bd.
e..bd.
efffd.
]],
  [[
11 kraz
aaab..
.ccb..
dddb..
.ee...
$$f...
..fggg
]],
  [[
11 alasia
..$abb
..$ac.
.ddac.
...ace
.fface
.gggce
]],
  [[
12 tianfu
..a.bb
..a..c
d.aeec
dffggh
...ijh
$$.ij.
]],
  [[
12 stellio
.a$bcc
da$be.
d..bef
dggbef
...bef
.hhhef
]],
  [[
13 haedus
a..bbb
a..cdd
ef.cg.
efhhgi
$$j..i
..jkki
]],
  [[
13 irena
.....a
bbcc.a
$dee.a
$d.fgg
hhhf..
.iii..
]],
  [[
14 mouhoun
......
.ab...
.abccd
eebf.d
ghhfid
g$$fid
]],
  [[
14 safina
aa.bc.
...bc.
$ddbc.
$ee.c.
ffg.c.
..ghh.
]],
  [[
15 salm
.aaa.b
..c..b
..cddd
$$ce..
...eff
......
]],
  [[
15 achernar
aa$bc.
d.$bc.
deeb..
ff.b..
gg.b..
......
]],
  [[
15 pincoya
ab$$c.
abdec.
ffdec.
..dgg.
......
hhh...
]],
  [[
15 jishui
$aaabc
$ddebc
..fegc
..fegh
iife.h
..fejj
]],
  [[
16 dalim
aaab.c
ddeb.c
f.eggc
f...h.
f.$$h.
fiiiii
]],
  [[
16 protome
.a$bcc
.a$bd.
...edf
gg.edf
hiiedf
hjjjdf
]],
  [[
16 shaowei
aabb.c
$$...c
dd...c
.eff.c
.e.ghh
ii.g..
]],
  [[
16 canopus
abbbcc
a.dd.$
eeff.$
...ghh
...gii
.jjkkk
]],
  [[
17 miram
aaa.bc
....bc
.d$$bc
.deff.
g.ehhh
giijj.
]],
  [[
17 ukdah
.aab..
..cb$.
ddce$.
.f.egg
hfii..
hjjkk.
]],
  [[
17 alrakis
aab...
..bccc
dd.e..
fggehh
f.$$.i
fjjj.i
]],
  [[
17 tianji
a..bbb
accc.$
addee$
a..fgg
hh.f..
iijjj.
]],
  [[
18 fafnir
aaab..
c..bdd
c..bee
f.$$g.
f.hhg.
fiiig.
]],
  [[
18 alawaidh
aabc$.
.dbc$.
edbc..
edfghh
edfg..
edii..
]],
  [[
18 aiolos
a$$bc.
a..bc.
a.dbee
ffd...
.gggh.
iijjh.
]],
  [[
18 aladud
...a..
b$ca..
b$cadd
b...ef
b.ggef
bhhhe.
]],
  [[
19 nikawiy
$$a..b
.ca.db
.ceed.
ff..d.
ggg.d.
hh....
]],
  [[
19 malmok
aabc..
..bc..
...cdd
.$..e.
.$ffe.
.ggge.
]],
  [[
19 acrux
$$a..b
cda.eb
cdffe.
gg..e.
hhh.e.
......
]],
  [[
19 thuban
..abbb
c.a.$d
cef.$d
cefggd
.hhijj
kkki..
]],
  [[
20 gumala
aabbcd
e...cd
efffcg
hhhicg
$$.i..
jjjj..
]],
  [[
20 phact
aaaabc
$.d.bc
$.deec
fffg.h
.iig.h
.jjj..
]],
  [[
20 botein
a..b..
accb..
..d..e
$$d..e
ffgg.h
iiiiih
]],
  [[
20 iklil
aa$bc.
d.$bce
dffbce
...bce
gg.bce
.hhh.e
]],
  [[
21 qigong
aaa..b
..c..b
.dceeb
.dfggb
hdf.ib
hd$$i.
]],
  [[
21 yujing
..abbb
cca.$d
.eff$d
.egggd
.ehh..
......
]],
  [[
21 macondo
aaab..
c..bdd
c.eb.f
c.e$$f
.....g
hhh..g
]],
  [[
21 buna
a..bbc
a...$c
dee.$f
d.ghhf
iigj..
..gjkk
]],
  [[
22 saiph
abbb.c
addeec
$$f...
ggfhi.
jjjhi.
kkk...
]],
  [[
22 izar
abbb.c
a..$.c
add$.c
ae..ff
.e.ggg
.ehhii
]],
  [[
22 aret
a..b..
accb.d
$$e..d
ffeggd
hhhhh.
......
]],
  [[
22 matar
a..bcc
a..b..
a.dd$.
aee.$.
a.f...
ggfhh.
]],
  [[
23 caph
aabccd
$$b..d
eeb..d
.fgg.d
hf.ijj
hkki..
]],
  [[
23 gaja
abbb$c
a...$c
a.d.ee
ffd..g
hhh..g
iijj..
]],
  [[
23 capella
a..bcc
a..bde
a.$$de
ffg.de
..ghhh
iijj..
]],
  [[
23 paradys
aab...
ccb..d
$eff.d
$egggd
.e.h..
iiihjj
]],
  [[
24 bubup
abbbbb
accd..
ef.dgg
ef$$.h
iij..h
kkj..h
]],
  [[
24 sadr
aa$bc.
d.$bc.
deebc.
...fg.
hh.fgi
.jjj.i
]],
  [[
24 kang
.aa.b.
ccc.b.
..deef
$$d..f
.ghhhf
.giijj
]],
  [[
24 dombay
a..$bb
ac.$de
fcggde
fchhhe
..i...
jji...
]],
  [[
25 udkadua
.aa.b.
cdd.b.
c.effg
$$e..g
.hh..i
jjjjji
]],
  [[
25 hunor
a.$bbc
a.$d.c
a..dee
ffggh.
.i.jh.
.i.jkk
]],
  [[
25 stribor
a..bcc
addb.e
$$f..e
ggfhhe
iiii..
jjjjj.
]],
  [[
25 matza
aa....
$..bb.
$cccc.
ddefg.
.hefg.
.hiig.
]],
  [[
26 nenque
a.$$b.
accdb.
..edff
gged.h
.iii.h
.jjj..
]],
  [[
26 alqubba
aa$bc.
d.$bc.
deebc.
ff.ghi
jj.ghi
.kkk.i
]],
  [[
26 bade
aab..c
ddb.ec
.f$$ec
gf.hii
gjjh..
..kkkk
]],
  [[
26 nashira
.a.$bb
.a.$.c
.add.c
eee..c
..f.gg
hhf.ii
]],
  [[
27 qedty
abccc.
ab.dee
.ffd.g
..h$$g
..h..g
iiii..
]],
  [[
27 tarandus
abcc$.
abde$.
abdeff
.bgg..
hb.i..
hjji..
]],
  [[
27 dziban
aab..c
debffc
degg.c
$$.h..
...hii
jjjj..
]],
  [[
27 alshain
a.....
abbb$c
add.$c
..effg
hhei.g
jjji..
]],
  [[
28 regulus
abccdd
ab.eff
.gge.h
..i$$h
..i..h
..jjjj
]],
  [[
28 fuer
a.$bb.
ac$...
acddee
ff.g..
hh.gi.
jjkki.
]],
  [[
28 wasat
aabbb.
$$c...
..cdee
ffcd.g
.hiiig
.h..jj
]],
  [[
28 polis
aa..bc
d$..bc
d$eebc
dfff..
.gghii
.jjhkk
]],
  [[
29 larawag
aaa...
..bccc
ddbefg
h$$efg
h..efi
hjjj.i
]],
  [[
29 tonatiuh
aa$...
b.$...
bcdd..
bceeff
....g.
hhiig.
]],
  [[
29 leidian
abbcdd
ae.cf.
ae$$f.
ggh.f.
..hiii
jjkk..
]],
  [[
29 skat
.abb$.
.a..$.
.acdde
.acffe
.agh..
iigh..
]],
  [[
30 pagru
aaab..
..cbdd
eecbfg
h.$$fg
h...fi
hjjj.i
]],
  [[
30 bagu
aa$.bc
d.$.bc
d.eeb.
fffgh.
ii.gh.
jj.g..
]],
  [[
30 elgafar
.abbbc
.a..dc
.a$$de
ffg.de
..ghh.
.iijj.
]],
  [[
30 diphda
.aab..
...bcd
.$eecd
.$fffd
gghi..
..hijj
]],
  [[
31 mira
abbbcd
aeffcd
.e.ggd
$$.h..
...hii
..jjjj
]],
  [[
31 kurhah
aabc.d
.$bc.d
.$.cee
ffgghi
.jj.hi
.kkk..
]],
  [[
32 leepwal
aaab.c
...b.c
ddeffg
h.eiig
h.$$j.
..kkj.
]],
  [[
32 hassaleh
..abcc
..ab$.
dda.$.
.effgg
.ehh.i
jjj..i
]],
  [[
33 mirach
a...b.
a.$$bc
..d..c
eedffg
hhhi.g
jjji..
]],
  [[
33 albali
aaa$..
b.c$.d
b.ceed
bfffgh
.i..gh
.i.jjj
]],
  [[
34 koeia
a..b..
accb..
...bdd
..e$$f
..e.gf
hhe.gf
]],
  [[
34 celaeno
a.bccc
a.b..d
eebffd
.gg$..
.h.$ii
.hjjj.
]],
  [[
35 tegmine
aabbcd
.effcd
.eggcd
$$.h..
i..hjj
ikkkk.
]],
  [[
35 shangwei
a.bccc
a.b.$.
deef$.
d..fgg
hh.f.i
jjkk.i
]],
  [[
36 hoggar
aab..c
..b..c
..b$$c
d..eff
dgge..
.hhe..
]],
  [[
36 huagai
...$aa
bcd$.e
bcdffe
bcgghi
..j.hi
kkj.hi
]],
  [[
37 ogma
aaa.bc
deffbc
de.g.h
d$$g.h
..ig..
..ijjj
]],
  [[
38 athebyne
.$aaab
c$..db
cee.df
c.ghhf
..gijj
kkki..
]],
  [[
39 gloas
abbbcd
a.eecd
..fggh
$$fi.h
jjji..
kkkkk.
]],
  [[
40 markeb
aab...
c$b.de
c$ffde
ggghde
...hii
.jjkk.
]],
}
