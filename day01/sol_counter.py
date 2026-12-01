import sys
from collections import Counter
def solve1(text):
    c = Counter(int(x) for x in text.split())
    top = c.most_common()
    a,b,d = top[0][0], top[1][0], top[2][0]
    return a*b*d
if __name__=='__main__': print(solve1(open(sys.argv[1]).read()))
