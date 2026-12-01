import sys
def solve1(text):
    nums=[int(x) for x in text.split()]
    cnt=[0]*(max(nums)+1)
    for n in nums: cnt[n]+=1
    best=sorted(range(len(cnt)), key=lambda v:-cnt[v])[:3]
    return best[0]*best[1]*best[2]
if __name__=='__main__': print(solve1(open(sys.argv[1]).read()))
