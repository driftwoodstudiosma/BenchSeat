import re,subprocess,sys
from docx import Document
from docx.shared import Pt, RGBColor, Inches, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
src,out,short=sys.argv[1:4]
md=open(src).read()
m=re.match(r'# (.+)\n\n(_(.+)_\n\n)?',md)
title=m.group(1); sub=m.group(3)
body=md[m.end():]
body=re.sub(r'!\[([^\]]*)\]\([^)]*14%20Estimate%20editor\.png\)',r'![\1](img/g14.png)',body)
open('tmp.md','w').write(body)
args=['pandoc','-f','gfm','tmp.md','-o','tmp.docx','--reference-doc=ref.docx','-M','title='+title]
if sub: args+=['-M','subtitle='+sub]
subprocess.run(args,check=True)
d=Document('tmp.docx')
NAVY=RGBColor(0x0B,0x20,0x33); GRAY=RGBColor(0x4A,0x58,0x66)
def pagebreak_before(p):
    pPr=p._p.get_or_add_pPr(); e=OxmlElement('w:pageBreakBefore'); pPr.insert(0,e)
first1=True
for p in d.paragraphs:
    sn=p.style.name
    if sn=='Heading 2' and (p.text.strip()=='Contents' or (first1 and re.match(r'1\.',p.text))):
        pagebreak_before(p)
        if re.match(r'1\.',p.text): first1=False
    if sn in ('Title','Subtitle'): p.alignment=WD_ALIGN_PARAGRAPH.LEFT
    if sn=='Subtitle':
        # rule under subtitle
        pPr=p._p.get_or_add_pPr(); b=OxmlElement('w:pBdr'); bt=OxmlElement('w:bottom')
        for k,v in (('val','single'),('sz','8'),('space','8'),('color','1B5D8C')): bt.set(qn('w:'+k),v)
        b.append(bt); pPr.append(b)
# images
for s in d.inline_shapes:
    r=s.height/s.width; s.width=Inches(2.3); s.height=int(Inches(2.3)*r)
# tables
W=Inches(6.5)
def cellshade(c,fill):
    tcPr=c._tc.get_or_add_tcPr(); sh=OxmlElement('w:shd'); sh.set(qn('w:val'),'clear'); sh.set(qn('w:color'),'auto'); sh.set(qn('w:fill'),fill); tcPr.append(sh)
for t in d.tables:
    tblPr=t._tbl.tblPr
    for e in tblPr.findall(qn('w:tblW')): tblPr.remove(e)
    w=OxmlElement('w:tblW'); w.set(qn('w:w'),str(int(W/635))); w.set(qn('w:type'),'dxa'); tblPr.append(w)
    bd=OxmlElement('w:tblBorders')
    for side in ('top','left','bottom','right','insideH','insideV'):
        e=OxmlElement('w:'+side); e.set(qn('w:val'),'single'); e.set(qn('w:sz'),'4'); e.set(qn('w:space'),'0'); e.set(qn('w:color'),'C9D3DD'); bd.append(e)
    for e in tblPr.findall(qn('w:tblBorders')): tblPr.remove(e)
    tblPr.append(bd)
    cm=OxmlElement('w:tblCellMar')
    for side,v in (('top',50),('bottom',50),('left',90),('right',90)):
        e=OxmlElement('w:'+side); e.set(qn('w:w'),str(v)); e.set(qn('w:type'),'dxa'); cm.append(e)
    tblPr.append(cm)
    for i,row in enumerate(t.rows):
        for c in row.cells:
            if i==0: cellshade(c,'E0EAF3')
            for p in c.paragraphs:
                p.paragraph_format.space_after=Pt(0); p.paragraph_format.space_before=Pt(0)
                for r in p.runs:
                    r.font.size=Pt(8.5)
                    if i==0: r.font.bold=True
        if i==0:
            trPr=row._tr.get_or_add_trPr(); h=OxmlElement('w:tblHeader'); trPr.append(h)
# header/footer
sec=d.sections[0]
def field(run,instr):
    for t,txt in (('begin',None),(None,instr),('separate',None),(None,'1'),('end',None)):
        if t: e=OxmlElement('w:fldChar'); e.set(qn('w:fldCharType'),t); run._r.append(e)
        elif txt==instr: e=OxmlElement('w:instrText'); e.set(qn('xml:space'),'preserve'); e.text=instr; run._r.append(e)
        else: e=OxmlElement('w:t'); e.text=txt; run._r.append(e)
sec.different_first_page_header_footer=True
hp=sec.header.paragraphs[0]; hp.text=''; hp.alignment=WD_ALIGN_PARAGRAPH.RIGHT
r=hp.add_run(short); r.font.size=Pt(7.5); r.font.color.rgb=GRAY; r.font.name='Arial'
fp=sec.footer.paragraphs[0]; fp.text=''; fp.alignment=WD_ALIGN_PARAGRAPH.RIGHT
def fr(txt=None,instr=None):
    r=fp.add_run(txt or ''); r.font.size=Pt(7.5); r.font.color.rgb=GRAY; r.font.name='Arial'
    if instr: field(r,instr)
fr('Page '); fr(instr='PAGE'); fr(' of '); fr(instr='NUMPAGES')
d.core_properties.title=title; d.core_properties.author='Chris Paine'
d.save(out)
