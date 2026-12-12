import re,sys,json,subprocess
src=open(sys.argv[1],encoding="utf-8").read()
script=re.search(r'<script type="text/x-dc" data-dc-script[^>]*>(.*?)</script>',src,re.S).group(1)
js="class DCLogic{constructor(){this.props={};}}\n"+script+"\nconsole.log(JSON.stringify(new Component().renderVals()));"
vals=json.loads(subprocess.run(["node","-e",js],capture_output=True,text=True,check=True).stdout)
body=re.search(r"</helmet>(.*)</x-dc>",src,re.S).group(1)
style=re.search(r"<style>(.*?)</style>",src,re.S).group(1)
def get(ctx,path):
    v=ctx
    for p in path.split("."): v=v[p]
    return v
def fill(t,ctx):
    return re.sub(r"\{\{\s*([\w.]+)\s*\}\}",lambda m:str(get(ctx,m.group(1))),t)
def expand(t,ctx):
    out=""; i=0
    while True:
        m=re.compile(r'<sc-for list="\{\{\s*([\w.]+)\s*\}\}" as="(\w+)"[^>]*>').search(t,i)
        if not m: out+=fill(t[i:],ctx); return out
        out+=fill(t[i:m.start()],ctx)
        depth=1; j=m.end()
        while depth:
            n=re.compile(r'<sc-for\b|</sc-for>').search(t,j)
            depth+= 1 if n.group(0)=="<sc-for" else -1; j=n.end()
        inner=t[m.end():j-len("</sc-for>")]
        for item in get(ctx,m.group(1)):
            c=dict(ctx); c[m.group(2)]=item
            out+=expand(inner,c)
        i=j
html=f"<!doctype html><html><head><meta charset=utf-8><style>{style}</style></head><body>{expand(body,vals)}</body></html>"
open(sys.argv[2],"w",encoding="utf-8").write(html)
