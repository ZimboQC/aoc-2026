import sys
def solve2(text):
    nums=[int(x) for x in text.split()]
    cnt=[0]*(max(nums)+1)
    for n in nums: cnt[n]+=1
    present=[v for v in range(len(cnt)) if cnt[v]>0]
    low=sorted(present, key=lambda v:cnt[v])[:3]
    return low[0]*low[1]*low[2]
if __name__=='__main__': print(solve2(open(sys.argv[1]).read()))
