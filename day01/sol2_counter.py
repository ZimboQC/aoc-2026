import sys
from collections import Counter
def solve2(text):
    c = Counter(int(x) for x in text.split())
    low = c.most_common()[::-1][:3]
    p=1
    for v,_ in low: p*=v
    return p
if __name__=='__main__': print(solve2(open(sys.argv[1]).read()))
