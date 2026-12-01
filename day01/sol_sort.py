import sys
def solve1(text):
    xs = sorted(int(x) for x in text.split())
    runs=[]; i=0
    while i<len(xs):
        j=i
        while j<len(xs) and xs[j]==xs[i]: j+=1
        runs.append((j-i, xs[i])); i=j
    runs.sort(reverse=True)
    p=1
    for _,v in runs[:3]: p*=v
    return p
if __name__=='__main__': print(solve1(open(sys.argv[1]).read()))
