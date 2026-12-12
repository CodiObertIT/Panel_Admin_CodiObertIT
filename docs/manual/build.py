"""Build both PDF guides / Generar ambas guías PDF.
Windows: python -m pip install reportlab
         python docs/manual/build.py
"""

from collections import OrderedDict
from html import escape
import json
from pathlib import Path
import re
import subprocess

from reportlab import __file__ as reportlab_path
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas
from reportlab.platypus import Paragraph

DOCS = Path(__file__).resolve().parent
PROJECT = DOCS.parent.parent
WIDTH, HEIGHT = A4
M = 46
CW = WIDTH - 2 * M
INK, MUTED, ACCENT, LINE, PAPER = '#173844', '#405b65', '#04685e', '#c9dcd8', '#eaf4ef'
TITLE = 'Panel Admin CodiObertIT'
VERSION = '1.3.1'
COPY = {
    'es': ('Manual de usuario', 'Guía de uso', 'Directorio de herramientas', '241 herramientas integradas · 11 categorías',
           'La línea de cada ficha indica el destino y sus argumentos. Las variables de ruta se resuelven en tu equipo.',
           'Continuación', 'Español', 'Índice', 'Versión'),
    'en': ('User guide', 'Using the panel', 'Tool directory', '241 built-in tools · 11 categories',
           'Each entry shows its target and arguments. Path variables are resolved on your computer.',
           'Continued', 'English', 'Contents', 'Version'),
}

# ES: Los PDF usan los datos del programa. La ruta temporal del equipo nunca se publica.
# EN: Read both catalogs from the product. Never publish the build computer's temp path.
CATALOG_SCRIPT = r"""
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$items = @(& '.\Panel Admin CodiObertIT.ps1' -CatalogOnly)
. .\Catalogo-idiomas.ps1
foreach ($item in $items) {
    $es = Get-CatalogText $item $true 'es'
    $en = Get-CatalogText $item $true 'en'
    $file = $item.File
    $argsText = $item.Arguments
    if ($item.Name -eq 'Carpeta temporal') { $argsText = '%TEMP%' }
    if ($item.Name -eq 'Administrador ODBC de 32 bits') { $file = '%SystemRoot%\SysWOW64\odbcad32.exe' }
    [pscustomobject]@{ es=$es; en=$en; file=$file; arguments=$argsText } | ConvertTo-Json -Compress
}
"""


def catalog():
    process = subprocess.run(
        ['powershell.exe', '-NoLogo', '-NoProfile', '-NonInteractive', '-Command', CATALOG_SCRIPT],
        cwd=PROJECT, capture_output=True, check=True, encoding='utf-8-sig'
    )
    return [json.loads(line) for line in process.stdout.splitlines() if line.strip()]


def load_fonts():
    folder = Path(reportlab_path).parent / 'fonts'
    for font, file in [('Vera', 'Vera.ttf'), ('VeraBold', 'VeraBd.ttf')]:
        pdfmetrics.registerFont(TTFont(font, str(folder / file)))
    pdfmetrics.registerFontFamily('Vera', normal='Vera', bold='VeraBold')


def style(name, font, size, leading, color):
    return ParagraphStyle(name, fontName=font, fontSize=size, leading=leading, textColor=color)


BODY = style('body', 'Vera', 10.1, 15.2, INK)
SUB = style('subheading', 'VeraBold', 13.0, 17.0, ACCENT)
SECTION = style('heading', 'VeraBold', 25.0, 31.0, INK)
ENTRY = style('entry', 'VeraBold', 10.1, 13.0, INK)
DESC = style('description', 'Vera', 9.0, 12.0, MUTED)
CMD = style('command', 'Courier', 8.3, 10.3, ACCENT)


def inline(value):
    safe = re.sub(r'\*\*(.+?)\*\*', r'<b>\1</b>', escape(value))
    return re.sub(r'\x60(.+?)\x60', r'<font name="Courier" color="#12594e">\1</font>', safe)


def paragraph(canvas, content, form, x, top, width):
    block = Paragraph(content, form)
    _, height = block.wrap(width, 1200)
    if canvas:
        block.drawOn(canvas, x, top - height)
    return top - height


def label(canvas, value, x, y, size=9, color=MUTED, bold=False):
    canvas.setFont('VeraBold' if bold else 'Vera', size)
    canvas.setFillColor(colors.HexColor(color))
    canvas.drawString(x, y, value)


def rule(canvas, x, y, width):
    canvas.setStrokeColor(colors.HexColor(LINE))
    canvas.setLineWidth(0.65)
    canvas.line(x, y, x + width, y)


def read_guide(language):
    text = (DOCS / f'{language}.md').read_text(encoding='utf-8').strip()
    intro, *chapters = text.split('\n## ')
    parsed = [tuple(section.strip().split('\n', 1)) for section in chapters]
    return intro.split('\n\n', 1)[1].strip(), parsed


def draw_record(canvas, record, y):
    name, description, command = record
    width = CW - 9
    y = paragraph(canvas, escape(name), ENTRY, M + 3, y, width)
    y = paragraph(canvas, escape(description), DESC, M + 3, y - 2, width)
    y = paragraph(canvas, escape(command), CMD, M + 3, y - 1, width)
    if canvas:
        rule(canvas, M + 3, y - 4, width)
    return y - 11


def directory_pages(entries, language):
    groups = OrderedDict()
    for entry in entries:
        local = entry[language]
        group = groups.setdefault(local['Category'], [])
        command = (entry['file'] + ' ' + entry['arguments']).strip()
        group.append((local['Name'], local['Description'], command))
    keys = list(groups)
    count = sum(map(len, groups.values()))
    if count != 241 or len(keys) != 11:
        raise ValueError(f'Update manual edition and counts / Actualiza la edición y los totales ({count}, {len(keys)}).')

    # ES: Reserva altura para cada ficha completa y evita un título huérfano.
    # EN: Keep each complete record together and avoid stranded headings.
    pages = [[]]
    available = HEIGHT - 153 - 53
    left = available
    page_for = {}
    for key, rows in groups.items():
        new_group = True
        i = 0
        while i < len(rows):
            h = -draw_record(None, rows[i], 0)
            needed = h + (35 if new_group else 0)
            if new_group and i + 1 < len(rows):
                needed -= draw_record(None, rows[i + 1], 0)
            if left < needed:
                pages.append([])
                left = available
                new_group = True
                continue
            if new_group:
                pages[-1].append(('group', key, i == 0))
                page_for.setdefault(key, len(pages) - 1)
                left -= 35
                new_group = False
            pages[-1].append(('entry', rows[i]))
            left -= h
            i += 1
    return pages, page_for, keys


def furniture(canvas, language, section, page, total):
    text = COPY[language]
    label(canvas, TITLE, M, HEIGHT - 30, 9.2, INK, True)
    canvas.setFont('Vera', 8.2)
    canvas.setFillColor(colors.HexColor(MUTED))
    canvas.drawRightString(WIDTH - M, HEIGHT - 30, section)
    rule(canvas, M, HEIGHT - 39, CW)
    rule(canvas, M, 39, CW)
    label(canvas, f'{text[8]} {VERSION}   /   {text[6]}', M, 23, 8.0)
    if page > 1:
        label(canvas, text[7], WIDTH / 2 - 22, 23, 8, ACCENT, True)
        canvas.linkRect('', 'contents', (WIDTH/2 - 26, 19, WIDTH/2 + 34, 36), thickness=0)
    canvas.setFont('Vera', 8)
    canvas.setFillColor(colors.HexColor(MUTED))
    canvas.drawRightString(WIDTH - M, 23, f'{page} / {total}')


def index_line(canvas, name, page, target, x, y, width):
    label(canvas, name, x, y, 9.0)
    canvas.setFillColor(colors.HexColor(ACCENT))
    canvas.setFont('VeraBold', 8.4)
    canvas.drawRightString(x + width, y, str(page))
    rule(canvas, x, y - 6, width)
    canvas.linkRect('', target, (x, y - 6, x + width, y + 13), thickness=0)


def guide(language, entries):
    strings = COPY[language]
    intro, chapters = read_guide(language)
    pages, starts, categories = directory_pages(entries, language)
    catalog_start = len(chapters) + 2
    total = len(chapters) + len(pages) + 2
    path = PROJECT / f'Manual.{language}.pdf'
    canvas = Canvas(str(path), pagesize=A4, pageCompression=1, invariant=1, lang=language)
    canvas.setTitle(f'{TITLE} | {strings[0]}')
    canvas.setAuthor('CodiObertIT')
    canvas.setSubject(strings[3])
    canvas.setCreator('CodiObertIT')
    canvas.bookmarkPage('contents')
    canvas.addOutlineEntry(strings[7], 'contents', 0)
    furniture(canvas, language, strings[7], 1, total)
    canvas.setFillColor(colors.HexColor(INK))
    canvas.roundRect(M, HEIGHT - 235, CW, 169, 11, fill=1, stroke=0)
    label(canvas, TITLE, M + 22, HEIGHT-105, 13, '#d7e9e3', True)
    label(canvas, strings[0], M + 20, HEIGHT-157, 35, '#ffffff', True)
    label(canvas, f'{strings[8]} {VERSION}    /    Windows x64    /    {strings[6]}', M+22, HEIGHT-203, 10, '#d7e9e3')
    end = paragraph(canvas, escape(intro), BODY, M, HEIGHT-265, CW)
    y = end - 44
    label(canvas, strings[7], M, y, 20, INK, True)
    y -= 42
    gap = 25
    left_width = CW * .52
    right_x = M + left_width + gap
    right_width = CW - left_width - gap
    label(canvas, strings[1], M, y, 11, ACCENT, True)
    label(canvas, strings[2], right_x, y, 11, ACCENT, True)
    for i, (name, body) in enumerate(chapters):
        index_line(canvas, name, i+2, f'guide-{i}', M, y-28-25*i, left_width)
    for i, name in enumerate(categories):
        index_line(canvas, name, catalog_start + starts[name], f'category-{i}', right_x, y-28-25*i, right_width)
    canvas.showPage()
    for i, (title, body) in enumerate(chapters):
        anchor = f'guide-{i}'
        canvas.bookmarkPage(anchor)
        canvas.addOutlineEntry(title, anchor, 0)
        furniture(canvas, language, strings[1], i+2, total)
        top = paragraph(canvas, escape(title), SECTION, M, HEIGHT-70, CW) - 14
        for line in body.splitlines():
            line = line.strip()
            if not line:
                continue
            if line.startswith('### '):
                top = paragraph(canvas, escape(line[4:]), SUB, M, top-9, CW) - 5
            elif line.startswith('- ') or re.match(r'^\d+\. ', line):
                prefix, value = line.split(' ', 1)
                label(canvas, ('•' if prefix == '-' else prefix), M, top-11, 9, ACCENT, True)
                top = paragraph(canvas, inline(value), BODY, M+18, top, CW-18) - 5
            else:
                top = paragraph(canvas, inline(line), BODY, M, top, CW) - 6
        if top < 45:
            raise ValueError(f'Guide overflow / Texto fuera de página: {title} ({top:.1f})')
        canvas.showPage()
    for page_index, records in enumerate(pages):
        furniture(canvas, language, strings[2], catalog_start + page_index, total)
        if page_index == 0:
            canvas.bookmarkPage('directory')
            canvas.addOutlineEntry(strings[2], 'directory', 0)
        label(canvas, strings[2], M, HEIGHT-83, 24, INK, True)
        label(canvas, strings[3], M, HEIGHT-107, 9.3, ACCENT, True)
        paragraph(canvas, escape(strings[4]), DESC, M, HEIGHT-118, CW)
        y = HEIGHT - 153
        for event in records:
            if event[0] == 'group':
                _, category, first = event
                if first:
                    anchor = f'category-{categories.index(category)}'
                    canvas.bookmarkHorizontalAbsolute(anchor, y + 8)
                    canvas.addOutlineEntry(category, anchor, 1)
                canvas.setFillColor(colors.HexColor(PAPER))
                canvas.roundRect(M, y-25, CW, 25, 4, fill=1, stroke=0)
                caption = category if first else f'{category}  /  {strings[5].lower()}'
                label(canvas, caption, M+8, y-17, 11, ACCENT, True)
                y -= 35
            else:
                y = draw_record(canvas, event[1], y)
        if y < 52:
            raise ValueError(f'Directory overflow / Desborde de catálogo: {page_index} ({y:.1f})')
        canvas.showPage()
    title = 'Licencia de la tipografía' if language == 'es' else 'Typeface license'
    canvas.bookmarkPage('font-license')
    canvas.addOutlineEntry(title, 'font-license', 0)
    furniture(canvas, language, title, total, total)
    label(canvas, title, M, HEIGHT-86, 23, INK, True)
    provenance = ('Los PDF incorporan subconjuntos de Bitstream Vera Sans distribuidos con ReportLab. '
                  'Este es el aviso original que acompaña a las tipografías.' if language == 'es' else
                  'The PDFs embed subsets of Bitstream Vera Sans as distributed with ReportLab. '
                  'The original font license follows.')
    y = paragraph(canvas, escape(provenance), BODY, M, HEIGHT-106, CW) - 21
    license_path = Path(reportlab_path).parent / 'fonts' / 'bitstream-vera-license.txt'
    source = license_path.read_text(encoding='ascii').replace('\r\n', '\n')
    notice = source.split('Copyright\n=========\n', 1)[1].split('Copyright FAQ', 1)[0].strip()
    for block in notice.split('\n\n'):
        y = paragraph(canvas, escape(' '.join(block.split())), DESC, M, y, CW) - 10
    if y < 45:
        raise ValueError(f'Font license overflow / Licencia fuera de página: {y:.1f}')
    canvas.showPage()
    canvas.save()
    print(f'{path.name}: {total} pages')


if __name__ == '__main__':
    load_fonts()
    data = catalog()
    for locale in ('es', 'en'):
        guide(locale, data)
