"""Independent step 3, sharing only the low-degree seeds with lift.py."""
from itertools import combinations
from functools import lru_cache
from pathlib import Path
import lift

@lru_cache(None)
def dual(rows):
    points = set().union(*rows)
    found = []
    for size in range(1, min(len(points),len(rows))+1):
        for choice in combinations(points,size):
            t=frozenset(choice)
            if all(t & r for r in rows) and not any(b <= t for b in found):
                found.append(t)
    return frozenset(found)

def restore(q,s):
    pts=set().union(*q)
    x=max(pts)+1
    optional=[r for r in q if len(r)>=s]
    for k in range(len(optional)+1):
        for unchanged in combinations(optional,k):
            base=frozenset(r if r in unchanged else r|{x} for r in q)
            extras=[None]
            if s<=3 and not unchanged and len(q)+len(dual(q))==3*(s-1):
                for j in range(s-1,4):
                    for old in combinations(pts,j):
                        d=frozenset(old)|frozenset(range(x+1,x+4-j))
                        if any(r<=d for r in q): extras.append(d)
            for d in extras:
                z=base if d is None else base|{d}
                if set.intersection(*(set(r) for r in z)): continue
                p=dual(z)
                if len(p)+len(z)<=3*s+1 and dual(p)==z:
                    yield z

def decode(q):
    return frozenset(frozenset(i for i in range(v.bit_length()) if v>>i&1) for v in q)

for log,counts in [('small',[28,79,9,0]),('repeat',[22,53,25,0])]:
    lift.open=lambda _:open(Path('expected')/(log+'.log'))
    c=set(map(decode,[(1,2),(1,2,4),(1,6)]))
    for s,n in enumerate(counts,2):
        seeds=set(map(decode,lift.low(s)))
        new={z for q in c for z in restore(q,s)}
        c=seeds|new
        print(log,s,'low',len(seeds),'restored',len(new),'union',len(c),flush=True)
        if len(c)!=n: raise ValueError((s,n))
