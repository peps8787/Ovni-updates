import glob,json,zipfile,os
d={}
for f in sorted(glob.glob('correctifs/1[12]*zip')):
 if f>='correctifs/123f' or f<'correctifs/119' or 'Compat' in f:continue
 z=zipfile.ZipFile(f)
 for e in json.loads(z.read('manifest.json'))['entries']:
  p=e['path']
  if not p.endswith('.gd'):continue
  if e['op'] in ('write','legacy'):
   n='payloads/'+p+'.bin'
   if n in z.namelist():d[p]=z.read(n).decode()
  elif p in d and 'anchor' in e:
   a=e['anchor'];c=d[p].count(a)
   if c!=1 and ('123' in f or p.endswith(('Operation.gd','Duel121L.gd'))):print(f,p,c,a[:50])
   if e['replacement'] in d[p]:continue
   if c==1:d[p]=d[p].replace(a,e['replacement'])
