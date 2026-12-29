# Independent certificate audit: no imports from the search or construction.
import json
from pathlib import Path
layers=json.loads(Path('layers.json').read_text())
assert list(map(len,layers))==[1,7,17,28,28,17,7,1]
assert len(set(sum(layers,[])))==106
for h in (2,3,4,5):
 top=(1<<(10+h))-1
 L=[]
 for row in layers:
  assert all(a>>10 in (0,3) for a in row)
  L.append([a if a<1024 else (a|top^4095) for a in row])
 for i,row in enumerate(L):
  for a in row:
   assert all(a==b or a&b!=a for b in row)
   if i:assert any(b&a==b for b in L[i-1])
   if i<7:assert any(b&a==a for b in L[i+1])
 F=set(sum(L,[]))
 for x in range(top+1):
  if x in F:continue
  # construct an explicit lower chain and upper chain by scanning layers
  prev=-1
  for row in L:
   v=next((a for a in row if (a&x in (a,x)) and (prev<0 or prev&a==prev)),None)
   if v is None:break
   prev=v
  # Instead check every possible layer choice if greedy selection fails
  if v is None:
   possible=[0]
   for row in L:
    possible=[a for a in row if (a&x in (a,x)) and any(b&a==b for b in possible)]
   assert possible,x
 print('block',h,'verified',top+1-len(F),'insertions')
