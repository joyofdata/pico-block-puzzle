-- (c) Raffael Vogler, SPDX-License-Identifier: GPL-3.0-or-later
-- puzzles.lua

pzl_txts = {
  [[
5 alzirr
....$.
aaaa$.
bcccc.
b.....
dd....
.eeee.
]],
  [[
5 mimosa
.a.$..
.a.$b.
.a..b.
.a..bc
.addbc
..ee..
]],
  [[
5 tarazed
.a..bc
.addbc
.a.e..
ff.e..
...e..
$$.e..
]],
  [[
5 siguai
......
..aabb
....cc
d$$..e
d....e
dfffgg
]],
  [[
6 sceptrum
abbbb.
a...cd
..e.cd
..e.cd
..e.cd
$$e.cd
]],
  [[
6 alioth
..aaaa
.bbbcc
.ddddd
$$...e
.....e
.....e
]],
  [[
6 cujam
...$..
a..$..
a....b
a...cb
adddcb
eeffcb
]],
  [[
6 alshain
....$.
ab..$.
ab....
abccc.
a.ddd.
aeeee.
]],
  [[
7 leidian
.aaa.$
.....$
.bc.dd
.bcee.
...f..
...fgg
]],
  [[
7 sarvvis
.ab...
.abcc.
.d..e.
.dffe.
$$.g..
...g..
]],
  [[
7 kang
....a.
....a.
..$.a.
bb$.a.
cddeee
cff...
]],
  [[
7 koit
.$..a.
b$..a.
bcc.a.
..d.a.
..d...
eed...
]],
  [[
8 nyamien
.a.bcc
.a.b.d
.a.b.d
.a.b.d
...bed
..$$ed
]],
  [[
8 guqi
a.....
a....b
ac..$b
acdd$b
..efgg
..ef..
]],
  [[
8 sharjah
..aaaa
b....c
bddeec
.f.gg.
.f.hi.
$$.hi.
]],
  [[
8 bosona
aab..c
.db..c
.dee.f
.ggh.f
...hii
$$.h..
]],
  [[
9 alpherg
......
..a...
bba$..
ccc$..
deee..
d.ff..
]],
  [[
9 kurhah
abcccc
ab.dee
a..df.
a..df.
a.$$f.
....f.
]],
  [[
9 alawaidh
a...b.
acc.b.
a.deef
$$d..f
.....g
..hhhg
]],
  [[
9 tianyi
......
aa....
$.bb..
$ccc..
ddde..
ff.e..
]],
  [[
10 taika
..aa..
..bccc
..bdd.
.eefgg
.$$f.h
.....h
]],
  [[
10 hatysa
.aaa.b
.cccdb
ee.$db
.f.$..
.f.ggg
......
]],
  [[
10 jabbah
..a$.b
cca$.b
.da...
.da..e
fdgg.e
fhh..e
]],
  [[
10 naga
..aa..
.bbb.c
..$$.c
ddee.c
ff.ghh
...g..
]],
  [[
10 sawyqed
ab...$
abccc$
dee.f.
dgg.f.
..hiii
jjh...
]],
  [[
10 scheat
ab..c$
abddc$
a.....
..efff
gge.hh
.iiiii
]],
  [[
11 achernar
.....$
aabcc$
.dbeff
.d.e..
g..ehh
giii..
]],
  [[
11 poerava
aaaaa.
b.....
b.cddd
b.ceef
.gghif
.$$hif
]],
  [[
11 kamelos
aabbc.
...$c.
dd.$c.
e.fff.
eggg.h
eiijjh
]],
  [[
11 darlugal
..$.aa
..$..b
c....b
cddeeb
fffgh.
.iigh.
]],
  [[
11 rangifer
...aaa
bb...c
dd..$c
eeee$c
.fgggg
.fhhh.
]],
  [[
11 zibbatu
..$$ab
..cdab
e.cdff
egg...
ehhiii
jjj...
]],
  [[
12 caph
aaab..
cd.bee
cdfffg
hh...g
....ij
$$..ij
]],
  [[
12 morava
.aa...
.bbcc.
ddd...
..$eee
..$f..
gggf..
]],
  [[
12 alrescha
.aabbb
$$...c
ddd..c
eeeeec
fggghh
f.....
]],
  [[
12 titawin
aaa.b.
.c..bd
.c$$bd
.e.ff.
gehhh.
giijj.
]],
  [[
12 fawaris
$$ab.c
d.ab.c
dee..c
dfffgg
..hhhh
....ii
]],
  [[
12 albaldah
aa.b..
.c.b$.
.cdd$.
ecff..
ecggg.
......
]],
  [[
13 aladfar
a$$.b.
a..cb.
a..cdd
.eec..
..fggg
..f...
]],
  [[
13 alasia
...aab
ccc.$b
dde.$b
f.e..b
fgg..b
fhhhh.
]],
  [[
13 nushagak
aabb..
$.ccdd
$eeeee
ff...g
hhhhhg
iiijj.
]],
  [[
13 matar
aab..c
ddb$ec
fgg$eh
f....h
i..jjj
ikkk..
]],
  [[
13 acrux
.abbb.
.accd$
ee.fd$
..gfhh
iig...
..jjjj
]],
  [[
13 tianguan
aab...
..b..c
..bddc
ee..fc
ghh.fc
g$$.fc
]],
  [[
14 hadar
.$.a..
.$.a..
bb.a..
cddee.
c.fgg.
c.fhhh
]],
  [[
14 ping
aa..bc
$$.dbc
e..dfc
egggfc
e..hii
...hjj
]],
  [[
14 bubup
aabbcd
$$.ecd
fffe.d
g.....
ghhhii
......
]],
  [[
14 intan
.aa.bb
.ccdee
..fdgg
..f$$h
..ijjh
..ikkh
]],
  [[
14 rasalas
aaaa..
bc.dee
bc.dfg
hc$$fg
h....g
hiii..
]],
  [[
14 xami
.abccd
.abe.d
...e.f
ggge.f
$$h...
..h.ii
]],
  [[
15 maia
a..bbb
a..cdd
aeec..
fgh..$
fghii$
jjhkkk
]],
  [[
15 buranun
aa.bc$
...bc$
.d.e..
.d.eff
.dgghh
iijj..
]],
  [[
15 zibal
a.bbbb
accccc
ddddde
.fg$$e
.fgh.e
...hii
]],
  [[
15 jishui
abb..c
add.ec
afffec
..g...
$$gh..
...hii
]],
  [[
15 zavijava
aabc..
debcff
debgh.
d..gh.
dii.hj
..$$hj
]],
  [[
15 mekbuda
aa....
bcc..d
beeeed
ffff$g
.h..$g
.h.iii
]],
  [[
15 castula
aaab.c
$$.b.c
ddee.c
f..ggg
f.....
fhhhii
]],
  [[
16 gang
..a...
bba...
.cadd.
.ceef.
....fg
$$..fg
]],
  [[
16 castor
abbbc.
ad$$c.
edf...
e.fghh
e..g.i
jjjg.i
]],
  [[
16 phecda
abccc$
abdee$
afdg..
afdg..
afhgii
jjhg..
]],
  [[
16 bunda
aaa...
bbcc.$
ddddd$
eefff.
ghhhii
g.jjkk
]],
  [[
16 zaurak
aaa..$
bccc.$
bdef..
bdefgg
hdii..
hjjjkk
]],
  [[
16 kenemu
$$a..b
cda.eb
cdffe.
c...e.
ggg.e.
hh....
]],
  [[
16 dubhe
....ab
...$ab
ccc$ab
dd...b
ef.ggb
efhhii
]],
  [[
17 tupi
..abbb
c.ad.$
ceed.$
...dff
gghhh.
...iii
]],
  [[
17 illyrian
aaaa..
bbb...
ccddd.
$eeeff
$....g
hhiiig
]],
  [[
17 taiyi
aaabc.
..dbc.
$$dbe.
.ff.e.
g..hh.
giii..
]],
  [[
17 meleph
...ab.
c..ab.
c$$abd
.....d
.efggd
.efhhh
]],
  [[
17 noquisi
ab...$
abcc.$
...d..
eeed..
f.g...
f.ghhh
]],
  [[
17 alrakis
.abb.$
caddd$
caeeff
..g.hh
..giii
jjjj..
]],
  [[
17 baekdu
.abb..
caddee
c..fgg
chhf.i
..j$$i
..j...
]],
  [[
18 nenque
aa.b..
...b..
c$$bde
c...de
fghhde
fgiii.
]],
  [[
18 rapeto
abcccd
abeffd
gbe..d
gbehhi
....ji
$$..j.
]],
  [[
18 edasich
aa..bc
ddeebc
.fffgc
hhh$gc
i..$jj
i.kkk.
]],
  [[
18 alshat
abbb..
a.cc.$
addee$
fgghii
f..h..
jjjjj.
]],
  [[
18 sabik
..abcc
d.abef
d$$.ef
ggg..f
hhiii.
.jjjjj
]],
  [[
18 funi
...a.b
cdda.b
c.effb
$$e.g.
hijjg.
hi..kk
]],
  [[
18 urinnu
abb...
ac.dd$
ecfff$
egggh.
..i.h.
..ijjj
]],
  [[
19 qedty
aab$c.
..b$c.
deffc.
de....
ge.hh.
geiijj
]],
  [[
19 lesath
a.b.cc
a.bdd$
eeff.$
...ghh
...g..
iiigjj
]],
  [[
19 udang
..a...
bbac..
d.acee
dff..$
dggg.$
dhhhii
]],
  [[
19 liesma
aabb..
..cddd
eec.fg
hi$$fg
hi..f.
h.....
]],
  [[
19 sulafat
aaa...
b.cccd
b.effd
g.ehhh
g$$.ij
.kk.ij
]],
  [[
19 peacock
abbbb$
accc.$
a..dee
a..dff
ggghh.
iijjj.
]],
  [[
19 baijiu
abccd$
ab.ed$
affe..
ggh...
i.hjjj
ikkk..
]],
  [[
20 elnath
aabccd
$$b.ed
.f..ed
.fgge.
.fhhh.
.ii...
]],
  [[
20 dofida
a.....
abb.cd
eefgcd
$$fghd
.ijjh.
.ikkk.
]],
  [[
20 mizar
$$ab.c
d.ab.c
d.aeec
fg..hc
fgiihc
.jj...
]],
  [[
20 lerna
.abcdd
eabc..
e..c$.
effg$h
eijg.h
eijkkh
]],
  [[
20 lich
..abbb
ccad..
eeed.$
.fghh$
ifg...
ifjjkk
]],
  [[
20 heng
abcccd
abeeed
abffgh
....gh
$$i...
..ijjj
]],
  [[
20 montuno
..a..b
cca..b
d$$..b
deefff
gghhh.
iiijj.
]],
  [[
21 albireo
..a.bc
dda.bc
e$....
e$fff.
g..h..
giih..
]],
  [[
21 krios
......
..abcd
$$abcd
eefbcd
ghfii.
gh....
]],
  [[
21 chalawan
.a....
ba$$cd
beefcd
b..fgg
bhhf..
biii..
]],
  [[
21 zosma
aa.$..
bb.$..
.c.ddd
.c..ee
ffgg.h
iii..h
]],
  [[
21 sheratan
abbccd
aeefgd
...fgh
$$ifjh
..i.j.
..ikk.
]],
  [[
21 honores
aaabb$
ccde.$
f.degg
fhheii
jjkk..
......
]],
  [[
21 iklil
aa..bc
d...bc
d$$.ec
ffg.e.
.hgii.
.hjjjj
]],
  [[
22 paradys
..aaaa
bb.c..
.d.cee
.d.$$f
ghh.if
gjjjif
]],
  [[
22 atik
...$aa
bb.$.c
.deefc
gd..f.
ghhhfi
.jjkki
]],
  [[
22 gouguo
$.aabb
$.cdee
ffcd..
.ggg.h
.....h
iiijjh
]],
  [[
22 mebsuta
aabbc.
d$$ec.
dfgehh
dfgii.
.f....
jjj...
]],
  [[
22 pollux
aa..b.
c$..b.
c$ddb.
effgh.
e.igh.
..ijjj
]],
  [[
22 shakh
aabbc.
.$$dc.
.e.dff
.egg.h
.ei..h
..ijjj
]],
  [[
22 phact
..abbb
cca.$.
.dee$f
.dgggf
.dhh..
ii....
]],
  [[
23 rotanev
a.bccd
a.b$.d
aee$ff
.g.hhh
.g.iii
jjj...
]],
  [[
23 gudja
abb..c
a.dd.c
aeee..
ff.$gg
.h.$..
.h.iii
]],
  [[
23 alnitak
.abbc.
.a$.c.
dd$.e.
fgg.e.
fhh.e.
f..ii.
]],
  [[
23 tianlin
a..bcc
addb.e
$$f..e
..fgge
hhhhh.
...iii
]],
  [[
23 paloma
..abbc
$$a.dc
eff.dc
e..gg.
eh.ii.
ehjjkk
]],
  [[
23 ligong
aa.b$.
cddb$e
cfghhe
ifg..e
ijjj.e
i.kkkk
]],
  [[
23 alruba
..abcc
..abdd
$$a..e
.fff.e
.gghhe
......
]],
  [[
24 ashlesha
abbccc
addee.
fff.gh
iii.gh
$$j...
..j.kk
]],
  [[
24 mago
ab$$c.
abdec.
a.deff
a.gggh
a..iih
jjjkkh
]],
  [[
24 spica
aaa.b.
$$c.bd
..ceed
..cffd
ggg..d
.hh.ii
]],
  [[
24 guanna
$.aaaa
$bbc..
ddecff
..eggh
.iii.h
jj..kk
]],
  [[
24 larawag
...abb
...a$c
ddee$c
fgghhc
f.iii.
jjjj..
]],
  [[
24 rhombus
aaa..b
ccd..b
$$d..b
efgghh
efiijj
kkkk..
]],
  [[
24 tureis
aab$cd
.eb$cd
.effc.
gg..c.
hh..c.
.iijj.
]],
  [[
25 koeia
ab$$c.
abd.c.
..dee.
ff..g.
hhh.g.
ii....
]],
  [[
25 aldhibah
aaabcd
...bcd
ee.bfd
$gg.fh
$.i.fh
jjikk.
]],
  [[
25 emiw
aabcde
f.bcde
f$$g.e
fh.g..
.hii..
jjjkk.
]],
  [[
25 porrima
aaa.bc
ddeebc
$$.f..
ghhf..
g.ijjj
kki...
]],
  [[
25 nandou
.....a
bcde.a
bcdeff
ggge.h
..i$$h
jji.kk
]],
  [[
25 moriah
.aabb.
ccd$..
e.d$ff
eggghi
ejj.hi
kk..h.
]],
  [[
25 miram
abbb.c
a$$d.c
e..dff
eggd..
e.hii.
..hjjj
]],
  [[
26 schedar
aab.cc
d.beee
d..$.f
ghh$.f
gijjjk
.i...k
]],
  [[
26 nusakan
.aaaaa
bbbccd
eeeffd
$$g..d
h.gij.
hkkij.
]],
  [[
26 athebyne
abc$dd
abc$ef
.bggef
.b.hh.
.b.ii.
jjkk..
]],
  [[
26 asuusiha
aa....
$.bbb.
$ccccd
eefghd
.ifgh.
.ijjh.
]],
  [[
26 libertas
ab.cdd
ab.c$.
efff$g
e.hiig
..h...
jjh...
]],
  [[
26 capella
aabbbc
dddddc
..efgg
h.efij
h.$$ij
...kkk
]],
  [[
26 adhafera
abc$dd
abc$.e
.bff.e
ggh..i
jjh..i
kk...i
]],
  [[
27 belel
a...bc
adddbc
..ef..
..efgg
.$$fhi
.jj.hi
]],
  [[
27 maru
aa.$.b
.cc$.b
.d.eeb
.dffgb
hhi.g.
..ijjj
]],
  [[
27 shengong
abccdd
ab.ef.
a$$efg
..hhfg
..ijjg
kki...
]],
  [[
27 tiangang
aa..bc
dee.bc
d.f.gg
$$f..h
iii..h
jjjjj.
]],
  [[
27 horna
aaa$..
b..$cc
bddeef
..ghhf
iig.jj
..gkkk
]],
  [[
27 maasym
a..bcc
a..b$d
aeef$d
aggf.d
a.h..i
jjhkki
]],
  [[
27 tonatiuh
..abbc
..a$dc
eef$dc
.gfhhh
.gii..
.gjjkk
]],
  [[
28 mirach
aa....
bb..$c
dddd$c
.e.fgg
.ehf.i
.ehjji
]],
  [[
28 giausar
aab...
.cbddd
.cbeef
g....f
g$$hij
kkkhij
]],
  [[
28 tianbian
a.bbb.
a..c$.
deec$.
d..cff
ggh..i
..hjji
]],
  [[
28 deltoton
.abccc
dabe$.
dffe$.
g..ehh
g.....
iijj..
]],
  [[
28 pagru
..a.bb
$$a.c.
deffc.
degggh
dii..h
djjkkh
]],
  [[
28 rastaban
a.$bb.
ac$...
acddee
ff.g..
hh.gi.
jjkki.
]],
  [[
28 wazn
a.$$.b
a.ccdb
aeefdg
a.hf.g
..hijj
kkki..
]],
  [[
29 achird
aa.b..
.c.b..
.cddee
ffghhi
j.gk.i
j$$k..
]],
  [[
29 haedus
.abb$c
.a.d$c
.a.dee
.aff..
.agh..
iigh..
]],
  [[
29 lumbung
abbcdd
aeecfg
..hcfg
$$h..i
..hjji
kkkkk.
]],
  [[
29 alwasl
aa$..b
.c$..b
dceee.
d..fff
...g..
hhhg..
]],
  [[
29 maenalus
aabbb.
$$c...
..cdee
ffcd.g
hijjjg
hi..kk
]],
  [[
29 menkib
aaa...
..b...
ccbdd.
eeffg.
h$$ig.
h..ijj
]],
  [[
29 biham
abbccd
a$$e.d
affe.d
..ghhd
..g.ii
jjg...
]],
  [[
30 islee
abcc$d
ab..$d
aeef.d
a.gfhh
a.giii
jjkk..
]],
  [[
30 algol
a....b
accc.b
..deff
ggde.h
.iij.h
.$$j..
]],
  [[
30 kronos
.a.bbb
ca...d
ca.eed
fff.$d
ggh.$.
iihjj.
]],
  [[
30 gomeisa
.abbcc
.a.dee
ffgd.h
i.g$$h
i...jh
kkkkj.
]],
  [[
30 zuogeng
a.$bb.
a.$c..
addce.
affce.
.ghh..
.giii.
]],
  [[
30 tianji
.abbbc
.a..dc
.a$$de
ffg.de
..ghh.
.iijj.
]],
  [[
30 revati
...abb
.$.acd
.$eecd
fff.cd
..ghhh
iigjj.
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
aaab..
...bcc
ddeb.f
g.e$$f
ghhhij
....ij
]],
  [[
31 kulou
aabb..
...cdd
effc.g
e$hhhg
.$i..g
jji.kk
]],
  [[
31 gigir
aa$.bc
d.$.bc
d.eebf
ggghif
jj.hi.
kk.h..
]],
  [[
31 uridim
.aab..
...bcd
e$ffcd
e$gggd
hhij..
..ijkk
]],
  [[
32 gasha
aaabbc
ddee.c
$$fg..
h.fgii
hjjj..
..kk..
]],
  [[
32 acamar
aaab$.
cddb$.
cefb..
.efgg.
hhi...
..ijjj
]],
  [[
32 marsic
abbb.c
a.de.c
ffdegg
.hhijj
.$$i..
..kk..
]],
  [[
32 regulus
aaa..b
$$c..b
dec.ff
deggh.
iii.hj
kkk.hj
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
..$aab
c.$deb
cffdeg
chh..g
ci.jjj
.ikk..
]],
  [[
33 fulu
..a..b
cca.db
.$eedb
f$.g..
fhhgii
..jjjj
]],
  [[
33 keid
aabbbc
d.ee.c
d..fff
.gggh.
$$ijh.
..ijkk
]],
  [[
33 muning
a.bccd
a.b$ed
aff$eg
hijjeg
hi....
.ikkk.
]],
  [[
33 timir
.$aabc
d$.ebc
dffe.c
d.ghhh
iigj..
...j..
]],
  [[
34 uklun
a..bbb
a.$$cd
..e.cd
ffeggh
iiij.h
kkkj..
]],
  [[
34 nihal
abbcc.
a..dee
affd.g
hhid.g
..i$$g
......
]],
  [[
34 atria
a.bcdd
a.bc$.
eeb.$.
fghhii
fg...j
kkk..j
]],
  [[
34 megrez
abcccd
ab$$ed
ffg.ed
..ghhd
iig...
.jjkk.
]],
  [[
34 misam
aaabc.
deebcf
dgghhf
$$i...
..i..j
kkkkkj
]],
  [[
35 azha
aa$...
b.$c..
bddc..
beffgg
.ehhi.
jjkki.
]],
  [[
35 alphard
aaa.bc
d.$$bc
deeffc
dggg..
hhhi..
jjjikk
]],
  [[
35 meissa
aaaaa.
bcdddd
bcee.$
bffg.$
h..gii
hjjjkk
]],
  [[
35 zhang
.a.bcc
.a.b..
.adde$
ffghe$
..ghii
.jjkk.
]],
  [[
35 albali
aa.$bc
d..$bc
deffbc
deghhc
iig...
jjkk..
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
...$aa
bcd$.e
bcdffe
bcgghi
..j.hi
kkj.hi
]],
  [[
36 adhil
..a..b
c.addb
c..eff
.$$eg.
hhhig.
jj.ig.
]],
  [[
36 karaka
a.bccc
a.bd..
a$$d.e
ffgg.e
hhii.e
jjkk..
]],
  [[
36 adhara
$$.abc
d..abc
deeefc
dgg.f.
hhi...
jjikkk
]],
  [[
37 diphda
aaa.bc
deffbc
de.g.h
d$$g.h
..ig..
..ijjj
]],
  [[
37 chechia
abb...
accc..
ddef..
ggefhh
..e$$i
.jjj.i
]],
  [[
38 tangra
a.bccc
a.bdde
ffbg$e
.hhg$e
.i...j
.ikkkj
]],
  [[
38 alrumh
.$aa.b
.$cccb
ddef..
..efgg
h.e..i
hjjj.i
]],
  [[
39 bade
...ab.
cccabd
$$.aed
f.ggeh
f.ijjh
kki...
]],
  [[
39 rana
aabbcd
.effcd
.eghhd
$$gi..
...ijj
..kkkk
]],
  [[
40 tianbang
aab...
c$b.de
c$ffde
ggghde
...hii
.jjkk.
]],
  [[
40 alkalban
aabccd
e.b$.d
e..$ff
egggh.
..iih.
jjkkh.
]],
}
