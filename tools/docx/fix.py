import sys,zipfile,re,shutil
from lxml import etree
W='http://schemas.openxmlformats.org/wordprocessingml/2006/main'
def q(t): return '{%s}%s'%(W,t)
def loc(e): return etree.QName(e).localname
PPR="pStyle keepNext keepLines pageBreakBefore framePr widowControl numPr suppressLineNumbers pBdr shd tabs suppressAutoHyphens kinsoku wordWrap overflowPunct topLinePunct autoSpaceDE autoSpaceDN bidi adjustRightInd snapToGrid spacing ind contextualSpacing mirrorIndents suppressOverlap jc textDirection textAlignment textboxTightWrap outlineLvl divId cnfStyle rPr sectPr pPrChange".split()
STY="name aliases basedOn next link autoRedefine hidden uiPriority semiHidden unhideWhenUsed qFormat locked personal personalCompose personalReply rsid pPr rPr tblPr trPr tcPr tblStylePr".split()
RPR="rStyle rFonts b bCs i iCs caps smallCaps strike dstrike outline shadow emboss imprint noProof snapToGrid vanish webHidden color spacing w kern position sz szCs highlight u effect bdr shd fitText vertAlign rtl cs em lang eastAsianLayout specVanish oMath".split()
SET="writeProtection view zoom removePersonalInformation removeDateAndTime doNotDisplayPageBoundaries displayBackgroundShape printPostScriptOverText printFractionalCharacterWidth printFormsData embedTrueTypeFonts embedSystemFonts saveSubsetFonts saveFormsData mirrorMargins alignBordersAndEdges bordersDoNotSurroundHeader bordersDoNotSurroundFooter gutterAtTop hideSpellingErrors hideGrammaticalErrors activeWritingStyle proofState formsDesign attachedTemplate linkStyles stylePaneFormatFilter stylePaneSortMethod documentType mailMerge revisionView trackRevisions doNotTrackMoves doNotTrackFormatting documentProtection autoFormatOverride styleLockTheme styleLockQFSet defaultTabStop autoHyphenation consecutiveHyphenLimit hyphenationZone doNotHyphenateCaps showEnvelope summaryLength clickAndTypeStyle defaultTableStyle evenAndOddHeaders bookFoldRevPrinting bookFoldPrinting bookFoldPrintingSheets drawingGridHorizontalSpacing drawingGridVerticalSpacing displayHorizontalDrawingGridEvery displayVerticalDrawingGridEvery doNotUseMarginsForDrawingGridOrigin drawingGridHorizontalOrigin drawingGridVerticalOrigin doNotShadeFormData noPunctuationKerning characterSpacingControl printTwoOnOne strictFirstAndLastChars noLineBreaksAfter noLineBreaksBefore savePreviewPicture doNotValidateAgainstSchema saveInvalidXml ignoreMixedContent alwaysShowPlaceholderText doNotDemarcateInvalidXml saveXmlDataOnly useXSLTWhenSaving saveThroughXslt showXMLTags alwaysMergeEmptyNamespace updateFields hdrShapeDefaults footnotePr endnotePr compat docVars rsids mathPr attachedSchema themeFontLang clrSchemeMapping doNotIncludeSubdocsInStats doNotAutoCompressPictures forceUpgrade captions readModeInkLockDown smartTagType schemaLibrary shapeDefaults doNotEmbedSmartTags decimalSymbol listSeparator".split()
def reorder(el,order):
    kids=list(el)
    def key(c):
        if not isinstance(c.tag,str): return -1
        n=loc(c)
        if etree.QName(c).namespace==W and n in order: return order.index(n)
        if loc(c)=='mathPr': return order.index('mathPr')
        return 999
    for c in kids: el.remove(c)
    for c in sorted(kids,key=key): el.append(c)
TBL='tblStyle tblpPr tblOverlap bidiVisual tblStyleRowBandSize tblStyleColBandSize tblW jc tblCellSpacing tblInd tblBorders shd tblLayout tblCellMar tblLook tblCaption tblDescription'.split()
TCP='cnfStyle tcW gridSpan hMerge vMerge tcBorders shd noWrap tcMar textDirection tcFitText vAlign hideMark'.split()
def fix_tree(root,name):
    for e in root.iter(q('tblPr')): reorder(e,TBL)
    for e in root.iter(q('tcPr')): reorder(e,TCP)
    for t in ('tblCellMar','tblBorders','tcBorders','tcMar','pBdr'):
        for e in root.iter(q(t)): reorder(e,'top left start bottom right end insideH insideV between bar tl2br tr2bl'.split())
    for e in root.iter(q('pPr')): reorder(e,PPR)
    for e in root.iter(q('rPr')):
        if e.text and e.text.strip(): e.text=None
        for c in e:
            if c.tail and c.tail.strip(): c.tail=None
        reorder(e,RPR)
    for e in root.iter(q('style')): reorder(e,STY)
    for e in root.iter(q('nsid')):
        v=e.get(q('val')); e.set(q('val'),v.zfill(8)[-8:].upper())
    for e in root.iter(q('pgMar')):
        for a,v in (('header','720'),('footer','720'),('gutter','0')):
            if e.get(q(a)) is None: e.set(q(a),v)
    if name=='word/settings.xml': reorder(root,SET)
src=sys.argv[1]; tmp=src+'.tmp'
zin=zipfile.ZipFile(src); zout=zipfile.ZipFile(tmp,'w',zipfile.ZIP_DEFLATED)
for it in zin.infolist():
    if it.filename.endswith('/'): continue
    data=zin.read(it.filename)
    if it.filename.startswith('word/') and it.filename.endswith('.xml'):
        root=etree.fromstring(data); fix_tree(root,it.filename)
        data=etree.tostring(root,xml_declaration=True,encoding='UTF-8',standalone=True)
    zout.writestr(it,data)
zout.close(); shutil.move(tmp,src)
