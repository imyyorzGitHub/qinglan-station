#!/usr/bin/env python3
"""Print the editable Chinese handbook with Chromium and installed Noto CJK."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import shutil, sys, base64, re, mimetypes
base=Path(__file__).resolve().parents[1]
dest=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else base/'build/handbook.pdf'
dest.parent.mkdir(exist_ok=True,parents=True)
with sync_playwright() as pw:
    browser=pw.chromium.launch(headless=True,executable_path=shutil.which('chromium'),args=['--disable-dev-shm-usage'])
    page=browser.new_page()
    source=(base/'docs/handbook.html').read_text(encoding='utf8')
    def embedded(match):
        path=(base/'docs'/match.group(0)).resolve()
        assert path.is_relative_to(base) and path.is_file()
        mime=mimetypes.guess_type(path.name)[0]
        return 'data:'+mime+';base64,'+base64.b64encode(path.read_bytes()).decode()
    source=re.sub(r'(?:\.\./game/assets/(?:fonts|art)/|images/)[a-z_0-9]+\.(?:png|ttf)',embedded,source)
    page.set_content(source,wait_until='load')
    page.emulate_media(media='print')
    page.evaluate('document.fonts.ready')
    info=page.evaluate("""() => Array.from(document.querySelectorAll('section')).map((e,i)=>{
        const f=e.querySelector('footer').getBoundingClientRect();
        const content=e.querySelector('footer').previousElementSibling.getBoundingClientRect();
        return {page:i+1, gap_mm:Math.round((f.top-content.bottom)*25.4/9.6)/10,
          missing:[...e.querySelectorAll('img')].filter(i=>!i.naturalWidth).length}
    })""")
    for line in info:print(line)
    page.pdf(path=str(dest),format='A4',print_background=True,prefer_css_page_size=True,outline=True,tagged=True)
    fields=page.evaluate("""() => [...document.querySelectorAll('.accept .box')].map(e=>{
        const r=e.getBoundingClientRect(), s=e.closest('section').getBoundingClientRect();
        return [(r.x-s.x)/s.width, (r.y-s.y)/s.height, r.width/s.width, r.height/s.height]
    })""")
    browser.close()
    if min(i['gap_mm'] for i in info)<2 or any(i['missing'] for i in info):
        sys.exit('Review page fit or missing illustrations.')

# Keep the original embedded fonts and all four links. Each box has an explicit
# appearance stream so the last page also works on a printed copy.
import pymupdf as fitz
from pypdf import PdfReader
assert len(fields)==6
doc=fitz.open(dest)
assert len(doc)==9
last=doc[-1]
w,h=last.rect.width,last.rect.height
for i,(x,y,dx,dy) in enumerate(fields):
    r=fitz.Rect(x*w,y*h,(x+dx)*w,(y+dy)*h)
    r.y0+=.9
    r.y1+=.9
    box=fitz.Widget()
    box.field_name=['post','graph','freight','prices','reports','backup'][i]
    box.field_label=['发券','可行域','装车','调价','辨表','续玩与复盘'][i]
    box.field_type=fitz.PDF_WIDGET_TYPE_CHECKBOX
    box.rect=r
    box.border_color=(.14,.39,.32)
    box.border_width=.85
    box.text_color=(.04,.33,.27)
    box.fill_color=(1.,1.,1.)
    box.field_value=False
    last.add_widget(box)
meta=doc.metadata
meta['title']='晴岚小站 · 运筹学教学大纲与验收手册'
meta['subject']='海风集市第一卷，复习至 3.S3 资源约束表导入'
meta['author']='晴岚小站'
doc.set_metadata(meta)
doc.need_appearances(False)
body=doc.tobytes(garbage=3,deflate=True)
doc.close()
dest.write_bytes(body)
check=PdfReader(dest)
assert len(check.get_fields())==6
for ref in check.pages[-1]['/Annots']:
    widget=ref.get_object()
    if widget.get('/Subtype')=='/Widget':
        assert widget['/AS']=='/Off' and '/Off' in widget['/AP']['/N'] and len(widget['/AP']['/N'])==2
assert check.trailer['/Root']['/AcroForm']['/NeedAppearances'].value is False
print('Checked 9 pages and 6 interactive boxes.')
