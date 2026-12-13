from docx import Document
from docx.shared import Pt, RGBColor, Inches
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
d=Document('ref.docx')
S={s.name:s for s in d.styles}
NAVY=RGBColor(0x0B,0x20,0x33); BLUE=RGBColor(0x1B,0x5D,0x8C); GRAY=RGBColor(0x4A,0x58,0x66)
def font(st,size=None,bold=None,color=None,italic=None,face='Arial'):
    f=st.font
    rpr=st.element.get_or_add_rPr(); rf=rpr.find(qn('w:rFonts'))
    if rf is None: rf=OxmlElement('w:rFonts'); rpr.insert(0,rf)
    for a in list(rf.attrib): del rf.attrib[a]
    for a in ('w:ascii','w:hAnsi','w:cs','w:eastAsia'): rf.set(qn(a),face)
    if size: f.size=Pt(size)
    if bold is not None: f.bold=bold
    if italic is not None: f.italic=italic
    if color is not None: f.color.rgb=color
for n in ['Normal','Body Text','First Paragraph','Compact','Block Text','Table Caption','Definition','Definition Term']:
    font(S[n],10,color=NAVY)
for n in ['Body Text','First Paragraph']:
    pf=S[n].paragraph_format; pf.space_before=Pt(0); pf.space_after=Pt(6); pf.line_spacing=1.15
pf=S['Compact'].paragraph_format; pf.space_before=Pt(0); pf.space_after=Pt(2); pf.line_spacing=1.1
spec={'Title':(24,True,NAVY,0,6),'Subtitle':(12,False,GRAY,0,14),'Heading 1':(22,True,NAVY,0,10),'Heading 2':(16,True,NAVY,20,8),'Heading 3':(12.5,True,BLUE,14,6),'Heading 4':(11,True,NAVY,12,4),'Heading 5':(10,True,NAVY,10,4)}
for n,(sz,b,c,bf,af) in spec.items():
    st=S[n]; font(st,sz,b,c,italic=False); pf=st.paragraph_format; pf.space_before=Pt(bf); pf.space_after=Pt(af); pf.keep_with_next=True
font(S['Verbatim Char'],8.5,face='Menlo')
font(S['Image Caption'],8.5,color=GRAY,italic=True)
font(S['Hyperlink'],color=BLUE)
sec=d.sections[0]
sec.page_width=Inches(8.5); sec.page_height=Inches(11)
sec.left_margin=sec.right_margin=Inches(1); sec.top_margin=sec.bottom_margin=Inches(0.9)
d.save('ref.docx')
