-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- puzzles.lua

pzl_txts = {
  [[
8 alzirr
......
aa....
...$..
bbb$..
cddd..
c.ee..
]],
  [[
8 mimosa
.a...b
.a...b
.cd..e
.cdffe
.cgh..
$$gh..
]],
  [[
8 tarazed
....a.
$...a.
$bb.a.
ccd...
eedff.
ggg...
]],
  [[
8 siguai
.aaaaa
...bcc
...bde
..$$de
.....e
fffff.
]],
  [[
8 sceptrum
.a$$bc
.ad.bc
.ad.bc
.ad.b.
..d.b.
..dee.
]],
  [[
9 alioth
aabb.$
...c.$
...cdd
.eee..
ffgg..
..hhii
]],
  [[
9 cujam
a..b..
accb..
a.$...
..$dd.
eee.f.
....f.
]],
  [[
9 alshain
......
..aaaa
.....$
bbbcc$
...dee
...dff
]],
  [[
9 leidian
$.....
$aaaaa
..bc..
ddbc.e
.ffgge
......
]],
  [[
9 sarvvis
.....a
.b...a
.bcc.a
.bddde
..f.ge
$$f.g.
]],
  [[
10 kang
...abc
dddabc
..e..c
..e...
$$e...
......
]],
  [[
10 koit
..a...
..abc.
$$abc.
.....d
.....d
eee..d
]],
  [[
10 nyamien
......
...a.b
.$$a.b
ccca.b
..deee
..d...
]],
  [[
10 guqi
$$a..b
c.adeb
cffdeb
c.....
cggg..
chhhii
]],
  [[
10 sharjah
a.$...
a.$...
abb.c.
....c.
....c.
ddeec.
]],
  [[
10 bosona
aaaaab
c....b
c....b
cddddb
$$..e.
....e.
]],
  [[
10 alpherg
a.$b..
a.$b..
c..d..
ceedff
....g.
hh..g.
]],
  [[
10 kurhah
.$...a
.$...a
bbbb.a
ccc...
dd....
..eeee
]],
  [[
11 alawaidh
..a...
..a$.b
cca$.b
.d...e
.dfffe
......
]],
  [[
11 tianyi
.a.$.b
.ac$.b
.acddb
....eb
....e.
fff.e.
]],
  [[
11 taika
...aa.
...bb.
$$c.d.
..c.de
..cffe
ggg..e
]],
  [[
11 hatysa
..a.$.
bba.$.
cda..e
cda..e
cdfffe
cgg...
]],
  [[
11 jabbah
a.bccd
a.b.ed
fff.ed
.g$$e.
.g....
.g....
]],
  [[
11 naga
aaab..
...b..
c..d..
c.$dee
c.$ffg
.hhh.g
]],
  [[
11 sawyqed
...$..
...$..
.abb.c
.a...c
.adeec
ffd.gg
]],
  [[
11 scheat
.....a
bbb..a
..c.dd
$$c.ef
ggg.ef
......
]],
  [[
12 achernar
.$$.ab
..cdab
..cdab
.eed.b
..fdgg
..f...
]],
  [[
12 poerava
abcccd
ab...d
a$$e.d
ffge..
..ghh.
......
]],
  [[
12 kamelos
aa$b..
c.$bdd
ceebf.
gg.bf.
hh..f.
......
]],
  [[
12 darlugal
..a..b
$$a..b
c...d.
cee.d.
cffgg.
hhh...
]],
  [[
12 rangifer
.....a
bb..$a
ccc.$d
eeee.d
.f.ggg
.f.hh.
]],
  [[
12 zibbatu
abbbbb
a..c..
dddc.e
$$...e
ffgg.e
hhhhh.
]],
  [[
12 caph
a...b.
a.$$bc
a.d..c
..deec
...fgg
hhhf..
]],
  [[
12 morava
aab...
..bcc$
ddde.$
.f.egg
.fhh..
...iii
]],
  [[
13 alrescha
..a..$
bba..$
cd....
cdeeff
gggg..
......
]],
  [[
13 titawin
$....a
$....a
bbbbba
ccdd..
eeee..
.fffgg
]],
  [[
13 fawaris
..$aa.
..$.b.
ccc.b.
..ddd.
.ee...
fff...
]],
  [[
13 albaldah
...aab
ccc.$b
dde.$b
f.e..b
fgg..b
fhhhh.
]],
  [[
13 aladfar
$aabc.
$.dbc.
eedbc.
..fbc.
..f.c.
.gggg.
]],
  [[
13 alasia
$aabbb
$ccd..
...d..
eefg..
..fg..
..fhhh
]],
  [[
13 nushagak
a.bccd
a.be.d
...e.f
ggge.f
$$h...
..h...
]],
  [[
13 matar
..a.bc
..adbc
.$$dbc
..edff
..egg.
hhh...
]],
  [[
14 acrux
..aaab
..cddb
..ceee
fff.g.
.$$.g.
.hh...
]],
  [[
14 tianguan
aab...
..b...
c.bdd.
cee.f.
.g..fh
.g$$fh
]],
  [[
14 hadar
..a...
b.accc
b.....
b$$def
...def
gggdef
]],
  [[
14 ping
aa....
bbb...
.ccddd
eeeee$
f....$
fggggg
]],
  [[
14 bubup
...a..
..ba..
$$bc.d
.e.c.d
.eff.d
.gghhh
]],
  [[
14 intan
ab.$c.
ab.$cd
ebffgd
e.h.g.
..hiii
jjj...
]],
  [[
14 rasalas
.abbc$
.ad.c$
eedfgg
hiif..
hjjj..
...kkk
]],
  [[
14 xami
..aab.
.cccbd
..$$bd
..effd
..eg..
hhhg..
]],
  [[
15 maia
aab$.c
ddb$.c
.....e
fggg.e
f...hh
fii.jj
]],
  [[
15 buranun
..$abb
..$a.c
...a.c
dd.e.c
fggehc
fiiihc
]],
  [[
15 zibal
a..bcc
addb.e
..fgge
$$f.he
..i.h.
..i.jj
]],
  [[
15 jishui
..abbb
..acdd
.$$cef
.g..ef
.ghhhf
......
]],
  [[
15 zavijava
aabc$d
.ebc$d
.ebf..
.ebf..
.ghh..
.giiii
]],
  [[
15 mekbuda
$$.ab.
...abc
dddaec
f.ggec
fhhiic
......
]],
  [[
15 castula
$aaa..
$..bcc
...bdd
eeffg.
.hhhg.
.iiii.
]],
  [[
16 gang
abb..c
adde.c
$$fegh
iif.gh
.jkkgh
.j....
]],
  [[
16 castor
a.bbc.
addec.
..fe.g
$$fe.g
......
hhhhh.
]],
  [[
16 phecda
.$aabb
.$cd..
eecd..
fggg..
fhh...
fiijj.
]],
  [[
16 bunda
.abbb$
.accc$
.addee
..f.gg
..fhhh
iiii..
]],
  [[
16 zaurak
..aab.
...cb.
...cdd
eeecfg
.h..fg
.h.$$g
]],
  [[
16 kenemu
aabbc.
deefc.
d$$fc.
d.g...
..ghhh
iijj..
]],
  [[
16 dubhe
...abb
$$.a.c
.d..ec
.dffec
ggghh.
.iii..
]],
  [[
17 tupi
aab$c.
d.b$c.
dee.cf
d.gggf
hh.iif
jjj...
]],
  [[
17 illyrian
.$...a
.$bb.a
cc.d.a
...d..
..eeee
..ffgg
]],
  [[
17 taiyi
abbb$.
acc.$.
..d.ee
..dfff
ggg..h
.iijjh
]],
  [[
17 meleph
..a.bb
c.a.de
c$$.de
ffggge
hhh...
..iijj
]],
  [[
17 noquisi
a.bbcd
a.e.cd
$$e.fd
gg.hf.
iiih..
jjj...
]],
  [[
17 alrakis
aab$.c
deb$.c
deff.c
d..ggg
..hhii
......
]],
  [[
17 baekdu
...abb
..ca..
..cddd
..c$$e
....fe
gghhfe
]],
  [[
18 nenque
aaa...
bbb.cd
$$e.cd
ffe.g.
hii.g.
h.jjj.
]],
  [[
18 rapeto
a.$bbc
a.$d.c
aeedfc
gghhf.
.ijj..
.ikk..
]],
  [[
18 edasich
aabcdd
..bcee
.f...g
.fh$$g
.fhiig
.jj...
]],
  [[
18 alshat
a$$bcd
a..bcd
a.ebff
gge.h.
.iiih.
jjjkk.
]],
  [[
18 sabik
abbbc$
ad..c$
adeeff
g..hii
g..hjj
kkkkk.
]],
  [[
18 funi
a$$bcd
a.ebcd
..effd
gggggh
iiii.h
.jjjjj
]],
  [[
18 urinnu
.abb.$
.a.c.$
dddc..
e.f.gg
e.fhhh
eiiiii
]],
  [[
19 qedty
.....a
bbbcca
...d..
...dee
f.g..h
f.g$$h
]],
  [[
19 lesath
$$a...
bca.de
bcffde
b...dg
hhh.dg
ii....
]],
  [[
19 udang
ab.cc.
ab..$d
eee.$d
..fgg.
..fhh.
iifjj.
]],
  [[
19 liesma
..$aa.
..$b..
cddbee
c..bff
cggg.h
.....h
]],
  [[
19 sulafat
aa$..b
..$ccb
deefg.
d..fg.
h..fii
hjjj..
]],
  [[
19 peacock
$aabcc
$ddb..
eef...
..fgg.
hhh.i.
jjkki.
]],
  [[
19 baijiu
aa...$
bb...$
.cddee
fc.ghh
fiig..
fjjjjj
]],
  [[
20 elnath
$aaaaa
$bbcc.
ddd.ef
ggg.ef
hhi...
..i.jj
]],
  [[
20 dofida
aab$c.
..b$cd
efggcd
ef....
hf.ii.
hfjjkk
]],
  [[
20 mizar
abcddd
abc.ee
.bc.fg
.bhhfg
...i.g
$$.i..
]],
  [[
20 lerna
a..$bb
acc$.d
aeee.d
ffg...
hhg.ii
jjj...
]],
  [[
20 lich
a.....
abb.cd
eefgcd
$$fghd
.ijjh.
.ikkk.
]],
  [[
20 heng
aab...
.cb...
.cddee
.ffghh
..ig.j
..i$$j
]],
  [[
20 montuno
a..bbb
a.ccde
$$f.de
..fggh
iiij.h
...j..
]],
  [[
21 albireo
abb$cd
a.e$cd
ffe.cg
.hijjg
.hi..g
.h....
]],
  [[
21 krios
$$abcd
efabcd
efgghd
eiiihd
...j.d
...jkk
]],
  [[
21 chalawan
.a.$bb
ca.$.d
ca.eed
f..ggh
fiiijh
kk..j.
]],
  [[
21 zosma
aabbcd
ef..cd
ef..gh
efiigh
..jkgh
$$jk..
]],
  [[
21 sheratan
aaaa..
b.cdd.
b.ceee
bff$g.
.h.$gi
.hjjji
]],
  [[
21 honores
aa$.bb
c.$..d
ceeefd
gghhfd
...ijj
.kki..
]],
  [[
21 iklil
aaa..b
..cddb
eec.fg
h$$ifg
h..if.
h..ijj
]],
  [[
22 paradys
..aaab
.cc.db
eee.db
$$f...
..f.gg
..f.hh
]],
  [[
22 atik
abccd.
abeedf
gb...f
g.hiij
..hk.j
$$hk.j
]],
  [[
22 gouguo
.aaa..
bbbc..
..dcee
$$dcfg
h...fg
hiiifg
]],
  [[
22 mebsuta
abccc$
ab.d.$
aeedff
g.hii.
g.hjj.
kkkkk.
]],
  [[
22 pollux
aaab.c
deeb.c
d.fbgg
$$f.hi
j.kkhi
j...h.
]],
  [[
22 shakh
...abb
ccca.d
.e$ffd
.e$ggd
h...i.
hjjji.
]],
  [[
22 phact
aaa...
$.bbb.
$cccc.
dde.f.
.ge.f.
.ghhf.
]],
  [[
23 rotanev
aaa$..
.bb$.c
..deec
ffd.gc
.hiigc
.h.jj.
]],
  [[
23 gudja
abb$cc
ad.$ef
adggef
.d..eh
iij..h
..jkkk
]],
  [[
23 alnitak
aabb.c
.dee.c
$dff.c
$d.ggg
hh.i..
jjjikk
]],
  [[
23 tianlin
.abbb.
ca..d.
ce$$d.
.effd.
..ghhh
iig...
]],
  [[
23 paloma
aa.b$.
cddb$e
cfghhe
ifg..e
ijjj.e
i.kkkk
]],
  [[
23 ligong
abbb.c
a.d..c
$$de.c
f..egg
fhhe..
iii...
]],
  [[
23 alruba
aaab.c
ddeb.c
..effc
.g..h.
.g$$h.
.giiii
]],
  [[
24 ashlesha
abb..c
addd.c
eefghh
iifgjj
..k...
$$k...
]],
  [[
24 mago
abcddd
abceef
.b$$.f
gg.h.f
...hii
jjkk..
]],
  [[
24 spica
ab$$c.
abdec.
a.deff
a.gggh
a..iih
jjjkkh
]],
  [[
24 guanna
......
..abcd
$$abcd
eefbcd
.gf...
.ghhh.
]],
  [[
24 larawag
abcccd
abeefd
ghhifd
g$$i..
g.....
jjjj..
]],
  [[
24 rhombus
aaab..
.ccb.d
$$e..d
..effd
ghhii.
gjjjkk
]],
  [[
24 tureis
..$abb
c.$ade
c.ffde
c.gg.h
ciii.h
jjj...
]],
  [[
25 koeia
aaa.b.
ccc.b.
..deef
$$d..f
.ghhhf
.giijj
]],
  [[
25 aldhibah
abbc..
ad.cee
.d$ffg
hh$..g
iii..g
jjkkkg
]],
  [[
25 emiw
abbcdd
a.ec..
$$e.fg
.hh.fg
iii.fg
jjkk..
]],
  [[
25 porrima
$aaaab
$.cddb
eecf..
...fgg
hhh.i.
jjkki.
]],
  [[
25 nandou
a..$bb
acc$.d
ae...d
.efffg
hhi.jg
kki.j.
]],
  [[
25 moriah
.$aab.
.$c.b.
ddcef.
ghhef.
g..eii
.jjj..
]],
  [[
25 miram
.$aab.
.$..b.
ccd.b.
e.dfff
egghh.
eiijj.
]],
  [[
26 schedar
..abb.
c.addd
cee$..
fgg$.h
fijjjh
.ikkk.
]],
  [[
26 nusakan
abb$.c
ad.$ec
adffec
.ghh..
.gijj.
kki...
]],
  [[
26 athebyne
abb$..
a..$cd
.effcd
.egggd
hhijj.
..ikk.
]],
  [[
26 asuusiha
abb$..
a.c$.d
e.cffd
e..ggd
hhh.id
jjkki.
]],
  [[
26 libertas
.$$abc
dd.abc
e..aff
egghh.
..ijjj
kki...
]],
  [[
26 capella
abc$dd
abc$ef
abggef
ab.hh.
.b.ii.
jjkk..
]],
  [[
26 adhafera
..abbb
ccad..
e..dff
egghhi
$$.jki
...jk.
]],
  [[
27 belel
$$.abc
d..abc
deffbc
deghhc
iig..c
jjkk..
]],
  [[
27 maru
.abb.c
.ade.c
..deff
ggdhii
j..hk.
j.$$k.
]],
  [[
27 shengong
aabbb.
$$c...
..cdee
ffcd.g
hijjjg
hi....
]],
  [[
27 tiangang
aab...
..bccc
..bdde
f....e
f$$ghi
jjjghi
]],
  [[
27 horna
aa..bc
.$..bc
.$ddb.
.eee..
.ffghh
.iigjj
]],
  [[
27 maasym
a...bc
adddbc
..ef..
..efgg
.$$fhi
.jj.hi
]],
  [[
27 tonatiuh
..abb.
c.add$
ceeff$
...ghh
iiig..
jjjgkk
]],
  [[
28 mirach
aa..b.
$.ccb.
$.deff
ggde..
..dhii
jjjh..
]],
  [[
28 giausar
..abb.
$$a.c.
deffc.
de.ggg
dhh..i
djjkki
]],
  [[
28 tianbian
.abccc
dabe$.
dffe$.
g..ehh
g.....
iijj..
]],
  [[
28 deltoton
a..$bb
ac.$.d
.cee.d
.cfggg
..f.hi
jjkkhi
]],
  [[
28 pagru
$$..ab
.c..ab
.cddab
..e.ff
gge..h
iiejjh
]],
  [[
28 rastaban
abccd.
ab.$d.
a..$ee
fff..g
hhijjg
..i..g
]],
  [[
28 wazn
.a.bcc
da.b.e
dffb.e
d.ghhh
$$g..i
jjkk.i
]],
  [[
29 achird
aaaaa.
bcdddd
bcee.$
bffg.$
h..gii
hjjj..
]],
  [[
29 haedus
aa...$
bcdd.$
bc.eee
fffg..
h.igjj
h.ikkk
]],
  [[
29 lumbung
.aaa.b
.ccc.b
..d.ee
..dffg
$$dh.g
iiih..
]],
  [[
29 alwasl
aaa...
..b...
ccbdd.
eeffg.
h$$ig.
h..ijj
]],
  [[
29 maenalus
.aabb.
ccd$..
e.d$ff
egggh.
eii.h.
jjkkh.
]],
  [[
29 menkib
a..bcc
addb.e
$$f..e
ggfhhe
iiiii.
jjkkk.
]],
  [[
29 biham
..$aaa
bb$c..
...cdd
effc.g
ehhh.g
e..iii
]],
  [[
30 islee
abcccd
ab.efd
ghhefd
g.iifd
..j.k.
$$j.k.
]],
  [[
30 algol
.aaabb
ccd..e
f.dgge
f$$h..
...hij
kkkhij
]],
  [[
30 kronos
abb.$c
adee$c
ad.fgg
ahhf..
..ijj.
..ikkk
]],
  [[
30 gomeisa
aa$.bc
d.$.bc
d.eebc
fffghi
jj.ghi
...g..
]],
  [[
30 zuogeng
abbbcd
aeeecd
$$fghi
jjfghi
...gkk
......
]],
  [[
30 tianji
.a.bbb
ca...d
ca.eed
fff.$d
ggh.$.
iihjj.
]],
  [[
30 revati
abbccd
a$$e.d
affe.d
.ghiid
.gh.jj
kkh...
]],
  [[
31 stellio
.abbb.
.acd$.
eecd$.
f..dgg
fhhii.
.jjkk.
]],
  [[
31 idigna
aabc.d
.$bc.d
.$.cee
ffgghi
.jj.hi
.kkk..
]],
  [[
31 kulou
.$aaab
.$cccb
ddef..
..efgg
..e..h
.iii.h
]],
  [[
31 gigir
a.bbcd
aeeecd
..fghh
iifgj.
...kj.
.$$k..
]],
  [[
31 uridim
aabb..
...cdd
effc.g
e$hhhg
.$i..g
jji.kk
]],
  [[
32 gasha
.aabcc
...bdd
..efgh
$$efgh
ijjjg.
ikkk..
]],
  [[
32 acamar
$.abb.
$.acdd
eeac.f
.gghhf
.iij..
kkkj..
]],
  [[
32 marsic
.abbc.
.adecf
$$degf
hiijgf
h..j..
h.kkk.
]],
  [[
32 regulus
abbb.c
a.d..c
a.deec
fff$..
.g.$hh
.giijj
]],
  [[
32 neichu
aaaaab
..cddb
$$c.ef
gghhef
i..jj.
i.kkk.
]],
  [[
33 naledi
aaab$.
ccdb$.
.edb..
.ef.gg
hhf..i
jjj..i
]],
  [[
33 fulu
.aabb.
..cddd
..c.ee
ffcggh
i$$j.h
i..jkk
]],
  [[
33 keid
abbc.d
a.$c.d
a.$eed
ffgghi
....hi
.jjkk.
]],
  [[
33 muning
aabbbc
d.ee.c
d..fff
.gggh.
$$ijh.
..ijkk
]],
  [[
33 timir
aaab..
$$cb.d
e.cffd
eggghi
jj..hi
kk..h.
]],
  [[
34 uklun
aaabc.
deebcf
dgghhf
$$i...
..i..j
kkkkkj
]],
  [[
34 nihal
aa$b.c
..$b.c
d.ee.c
d.ffgg
dhhhi.
jjkki.
]],
  [[
34 atria
a.bccc
a.bd..
a$$d..
eeff.g
hh...g
iijj.g
]],
  [[
34 megrez
aaab$c
deeb$c
dfgb..
.fghh.
iij...
..jkkk
]],
  [[
34 misam
a.bccc
a.b..d
eebffd
.gg$..
.h.$ii
.hjjj.
]],
  [[
35 azha
a.bccd
a.b.$d
eeb.$.
.fgghh
.fii.j
kkk..j
]],
  [[
35 alphard
.abccd
.abe.d
...eff
ggge.h
..i$$h
jji.kk
]],
  [[
35 meissa
abcc$.
ab.d$.
abedff
gbehh.
gbij..
kkij..
]],
  [[
35 zhang
...a.b
ccca.b
.dee.f
.dghhf
$$g...
..giii
]],
  [[
35 albali
...$aa
.bc$.d
ebcffd
ebgghi
..j.hi
kkj.hi
]],
  [[
36 alkarab
aabb.c
ddde.c
f..egg
f.hiij
$$h..j
..hkkk
]],
  [[
36 alnasl
aa$...
b.$c.d
beec.d
bfgghh
.f..i.
jjkki.
]],
  [[
36 adhil
$$.abc
d..abc
deeefc
dgg.f.
hhi...
jjikkk
]],
  [[
36 karaka
a.....
abbb..
ccde..
ffdegg
..d$$h
.iii.h
]],
  [[
36 adhara
aaab..
ccdb.e
ffdgge
h.iijk
h.$$jk
......
]],
  [[
37 diphda
.aaa.b
$$cd.b
..cdee
fggdhi
fj..hi
fjkkk.
]],
  [[
37 chechia
aa.b..
cccb.d
.efggd
.efhhi
$$f.ji
.kkkj.
]],
  [[
38 tangra
aabcd.
..bcd.
.$eed.
.$fghh
iifg..
.jjkk.
]],
  [[
38 alrumh
abbc.d
a..c.d
aeee.d
ffg.hh
$$g.i.
jjj.i.
]],
  [[
39 bade
aabbcd
.effcd
.eghhd
$$gi..
...ijj
..kkkk
]],
  [[
39 rana
...abb
.c.a$d
.cee$d
.cfffd
ggh...
iih.jj
]],
  [[
40 tianbang
aabccd
e.b$.d
e..$ff
egggh.
..iih.
jjkkh.
]],
  [[
40 alkalban
aaabbc
deffgc
de.hgi
d$$h.i
..jh..
..jkkk
]],
}
