# AoC 2026 jour 5 — Rhythmic Factory en jq (un outil fait pour filtrer du JSON).
# Usage : jq -Rnr -f micro.jq ../input.txt
# Les boutons deviennent un tableau de chaînes ; press est un filtre jq.
# Partie 1 : trois couches (ensembles = objets à clés texte). Partie 2 : parcours en largeur
# avec un tableau de 10 000 booléens et une file, dans un « until ».
def oct: if . < 8 then . else ((. / 8 | floor) | oct) * 10 + (. % 8) end;
def press($b):
  if $b == "oct" then oct
  elif $b == "bksp" then (. / 10 | floor)
  elif $b[0:1] == "*" then . * ($b[1:] | tonumber)
  elif $b[0:1] == "/" then (. / ($b[1:] | tonumber) | floor)
  elif ($b | contains("->")) then ($b | split("->")) as [$a, $c]
       | tostring | gsub($a; $c) | if . == "" then 0 else tonumber end
  elif . == 0 then ($b | tonumber)
  else (tostring + $b | tonumber) end;
[inputs] | join(" ") | [scan("\\[([^\\]]+)\\]")[0]] as $bt
| (reduce range(3) as $_ ({vu: {"0": 0}, cur: [0]};
      [.cur[] as $v | $bt[] as $b | $v | press($b)] as $nx
      | .vu as $old
      | .vu += ($nx | map({key: tostring, value: .}) | from_entries)
      | .cur = ($nx | unique | map(select($old[tostring] == null))))
   | [.vu[]] | add),
  ({vu: ([range(10000)] | map(false) | .[0] = true), q: [0], h: 0}
   | until(.h >= (.q | length);
       .q[.h] as $v | .h += 1
       | reduce ($bt[] as $b | $v | press($b) | select(. <= 9999)) as $w (.;
           if .vu[$w] then . else .vu[$w] = true | .q += [$w] end))
   | .q | add)
