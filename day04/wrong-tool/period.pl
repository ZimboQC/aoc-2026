#!/usr/bin/perl -n0777
# Jour 4 en regex : la période p échoue ssi une couleur connue (\1, lue sans avancer) retrouve,
# un nombre entier de fois p plus loin, une AUTRE couleur connue :
#     (?=([^?]))(?:.{p})+(?!\1)[^?]
# La regex (avec rétro-référence) fait tout le test ; perl ne fait que compter p = 1, 2, …
# Partie 1 : chaque ligne. Partie 2 : les lignes recollées.
sub per { my $s = shift; for my $p (1 .. length $s) { return $p if $s !~ /(?=([^?]))(?:.{$p})+(?!\1)[^?]/s } 0 }
my @l = split; my $t = 0; $t += per($_) for @l; print "$t\n", per(join "", @l), "\n";
