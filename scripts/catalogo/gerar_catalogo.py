"""Gera database/seeds/catalogo_aberto.sql com livros em português e suas capas.

Fonte: Open Library (openlibrary.org), base aberta de livros. É a mesma ideia
do Letterboxd, que usa a base aberta de filmes TMDB: aqui entra só a FICHA do
livro (título, autor, ano, gênero e capa), nunca o texto da obra.

Uso:  python scripts/catalogo/gerar_catalogo.py [quantidade]   (padrão: 1500)
Correções à mão: correcoes_livros.txt (livros) e mangas_e_hqs.txt (quadrinhos).
As respostas ficam em cache (pasta .cache), então rodar de novo é rápido.
"""
import hashlib, json, re, sys, time, unicodedata, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

AQUI = Path(__file__).resolve().parent
CACHE = AQUI / '.cache'
SAIDA = AQUI.parents[1] / 'database' / 'seeds' / 'catalogo_aberto.sql'
API_ENTRELINHAS = 'https://entrelinhas-lovat.vercel.app/api/livros'
OL = 'https://openlibrary.org'
META = int(sys.argv[1]) if len(sys.argv) > 1 else 1500

# (busca, quantos no máximo): os mais populares + reforço de autores daqui
BUSCAS = [
    ('language:por', 2400),
    ('language:por subject:"Brazilian fiction"', 200),
    ('language:por subject:"Brazilian literature"', 200),
    ('language:por subject:"Brazilian poetry"', 60),
    ('language:por subject:"Portuguese fiction"', 60),
    ('language:por subject:"juvenile fiction"', 200),
]

# Conteúdo adulto fica fora: o site é usado por estudantes
PROIBIDOS = re.compile(r'erotic|erótic|pornogra|sexual behavior|sex instruction|bdsm|sadomaso', re.I)

# (padrão no assunto, gênero, temática, classificação): ganha o gênero com mais votos
FICCAO = [
    (r'horror|ghost stories|vampire|terror stories', 'Terror', 'Mistério', '16'),
    (r'science[- ]fiction|dystopia|space opera|robots|time travel', 'Ficção Científica', 'Tecnologia', '12'),
    (r'fantas|magic|magia|wizard|witch|dragons|fairies|mytholog', 'Fantasia', None, '12'),
    (r'detective|mystery|thriller|suspense|crime|murder|serial killer', 'Suspense', 'Mistério', '14'),
    (r'short stories|\bcontos\b', 'Conto', None, '14'),
    (r'adventure|pirates|sea stories', 'Aventura', None, '12'),
]
FORMAS = [  # valem antes dos outros quando aparecem bem
    (r'poetry|poesia|\bpoems\b', 'Poesia', None, '12'),
    (r'\bplays\b|teatro|\btheater\b|tragedies|english drama|drama \(', 'Teatro', None, '12'),
]
NAO_FICCAO = [
    (r'biograph|biografia|memoir|autobiogra', 'Biografia', 'História', '12'),
    (r'philosoph|filosofia|ethics', 'Filosofia', 'Sociedade', '12'),
    (r'finance|money|investment|wealth|investing', 'Não Ficção', 'Finanças', 'L'),
    (r'business|management|leadership|marketing|entrepreneur', 'Não Ficção', 'Negócios', '12'),
    (r'self-help|success|habit|conduct of life|motivation|self-improvement|personal growth|self-reali[sz]ation',
     'Não Ficção', 'Desenvolvimento Pessoal', '12'),
    (r'psycholog|psychiat|psicolog|mental', 'Não Ficção', 'Psicologia', '14'),
    (r'computer|programming|software', 'Técnico', 'Tecnologia', 'L'),
    (r'health|medic|nutrition|\bdiet|terminal care', 'Não Ficção', 'Saúde', '12'),
    (r'\bhistory|história|\bhistoria|civili[sz]ation', 'Não Ficção', 'História', '12'),
    (r'\bscience|physics|biology|mathematics|cosmology|evolution|astronom', 'Não Ficção', 'Ciências', '12'),
    (r'politic|sociolog|social|economics|religio|spiritual|feminis', 'Não Ficção', 'Sociedade', '12'),
]
E_NAO_FICCAO = re.compile(r'non-?fiction|biography & autobiography|self-help|business & economics|political science|'
                          r'\bmedical\b|biography$', re.I)
E_FICCAO = re.compile(r'(?<!non)(?<!non-)(?<!non )fiction|\bnovel|romance|ficção|ficción|roman\b|short stories|'
                      r"children's stories|fantasy", re.I)
# rótulos de prateleira que juntam vários gêneros e confundem a contagem
MISTURADO = re.compile(r'fiction,? fantasy,? (& )?(horror|magic)|^nyt:|collectionid|reading level|motion pictures|'
                       r'science fiction & fantasy|comics', re.I)
INFANTIL = re.compile(r"juvenile|children|picture book|infantil", re.I)
JOVEM = re.compile(r'young adult|young-adult|teen|love|romance|high school|dating|vampire', re.I)
PESADO = re.compile(r'suicid|rape|sexual|incest|drug (abuse|addiction)|torture|serial (killer|murder)|self-harm|'
                    r'abused|domestic violence|erótic|adultery', re.I)
# a base não informa idade; para estes autores o assunto engana (parece juvenil, mas é para adultos)
IDADE_POR_AUTOR = {
    '18': ['Sarah J. Maas', 'E. L. James', 'Penelope Douglas', 'Ana Huang', 'Elle Kennedy', 'Sylvia Day', 'H. D. Carlton',
           'Rebecca Yarros', 'Anna Todd', 'J. R. Ward', 'Charles Bukowski', 'Sherrilyn Kenyon', 'Lynne Graham', 'Sharon Kendrick', 'Penny Jordan',
           'Abby Green', 'Chantelle Shaw', 'Carole Mortimer', 'Maureen Child', 'Susan Mallery', 'Jackie Collins',
           'Neva Altaj', 'Hubert Selby, Jr', 'Marquis de Sade', 'Vladimir Nabokov',
           'George R. R. Martin', 'Chuck Palahniuk', 'Bret Easton Ellis', 'Anaïs Nin', 'Henry Miller', 'Zana Kheiron'],
    '16': ['Colleen Hoover', 'Ali Hazelwood', 'Christina Lauren', 'Emily Henry', 'Tessa Bailey', 'Lucy Score', 'Diana Palmer',
           'Nora Roberts', 'Julia Quinn', 'Diana Gabaldon', 'Hanya Yanagihara', 'Kathleen Glasgow', 'Stephen King',
           'Freida McFadden', 'Jennifer L. Armentrout', 'Casey McQuiston', 'Elena Armas', 'Lisa Kleypas', 'Jojo Moyes',
           'Eloisa James', 'Danielle Steel', 'Sara Craven', 'Janet Dailey', 'Candace Bushnell', 'Cecily von Ziegesar',
           'Gillian Flynn', 'Ottessa Moshfegh', 'Dot Hutchison', 'Michel Houellebecq', 'Fernanda Melchor', 'Ariana Harwicz',
           'Rubem Fonseca', 'Patrícia Melo', 'Dalton Trevisan', 'Mariana Enríquez', 'Truman Capote', 'Jack Kerouac',
           'James Ellroy', 'Nico Walker', 'Raphael Montes', 'Elena Ferrante', 'Han Kang', 'Philip Roth', 'Jay Kristoff',
           'Steven Erikson', 'Andrzej Sapkowski', 'Karin Slaughter', 'Ken Follett', 'Douglas Stuart', 'Anthony Bourdain',
           'Kerri Maniscalco', 'Richard K. Morgan', 'Steven L. Peck', 'Garth Greenwell', 'Waris Dirie', 'Corinne Hofmann'],
}


def votos(regras, assuntos):
    placar = []
    for ordem, (padrao, genero, tema, idade) in enumerate(regras):
        n = sum(bool(re.search(padrao, a, re.I)) for a in assuntos)
        placar.append((n, -ordem, genero, tema, idade))
    return max(placar)

def baixar(url):
    CACHE.mkdir(exist_ok=True)
    arq = CACHE / (hashlib.sha1(url.encode()).hexdigest() + '.json')
    if arq.exists():
        return json.loads(arq.read_text('utf-8'))
    for tentativa in range(4):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'catalogo-livros/1.0'})
            dados = json.load(urllib.request.urlopen(req, timeout=60))
            arq.write_text(json.dumps(dados), 'utf-8')
            time.sleep(0.4)
            return dados
        except Exception as erro:  # rede instável ou limite de acesso
            ultimo = erro
            time.sleep(3 * (tentativa + 1))
    print('  falhou:', url[:90], ultimo)
    return None


def chave(texto):
    t = unicodedata.normalize('NFD', texto.lower())
    return re.sub(r'[^a-z0-9]', '', ''.join(c for c in t if unicodedata.category(c) != 'Mn'))


def limpar_titulo(t):
    t = unicodedata.normalize('NFC', t)
    t = re.sub(r'\s*[\(\[].*?[\)\]]', '', t)                       # (Em Portugues do Brasil)
    t = re.sub(r'\s*[-:,.]?\s*(edi[cç][aã]o|ed\.|vol(ume)?\.?\s*\d).*$', '', t, flags=re.I)
    return re.sub(r'\s+', ' ', t).strip(' .:;,-/')


# palavras pequenas ficam em minúscula no meio do título ("A Guerra Dos Tronos" -> "dos")
PEQUENAS = re.compile(r'(?<=[^\W_] |[,;!] )(?:De|Da|Do|Das|Dos|E|Em|No|Na|Nos|Nas|Com|Por|Para|Que|Um|Uma|O|A|Os|As|Ao|Aos|À|Às|Sem|Sob)'
                      r'(?= (?!Vinci))')


def arrumar_titulo(t):
    """Conserta os defeitos de digitação mais comuns nas fichas da base aberta."""
    m = re.match(r'(.+), (O|A|Os|As|Um|Uma)$', t)  # "Inocente, O" -> "O Inocente"
    if m:
        t = f'{m[2]} {m[1]}'
    if t.isupper() and ' ' in t:
        t = t.capitalize()
    t = t.replace(' - ', ': ')
    t = PEQUENAS.sub(lambda p: p[0].lower(), t)
    return t[0].upper() + t[1:]


# nomes como aparecem nas edições brasileiras
AUTORES = {
    'Leo Tolstoy': 'Liev Tolstói', 'Fiódor Dostoievski': 'Fiódor Dostoiévski', 'Niccolò Machiavelli': 'Nicolau Maquiavel',
    'Ivan Sergeevich Turgenev': 'Ivan Turguêniev', 'Eça de Queiroz': 'Eça de Queirós', 'Plato': 'Platão', 'Ovid': 'Ovídio', 'Jules Verne': 'Júlio Verne',
    'Vladimir Il’ich Lenin': 'Vladímir Lênin', 'Jorge Leal Amado de Faria': 'Jorge Amado', 'Robert Lawrence Stine': 'R. L. Stine',
    'Lisa Jane Smith': 'L. J. Smith', 'Henry Patterson': 'Jack Higgins', 'Gilbert Keith Chesterton': 'G. K. Chesterton',
    'Perkins, John': 'John Perkins', 'Nichols, Beverley': 'Beverley Nichols', 'Hal, Austin Elrod': 'Hal Elrod',
    'Elisabetta Dami': 'Geronimo Stilton', 'Cecília Benevides de Carvalho Meireles': 'Cecília Meireles',
    'Ana Cristina Cesare': 'Ana Cristina Cesar', 'Lukács György': 'György Lukács', 'Waldomiro Autran Dourado': 'Autran Dourado',
    'Peter A. Thiel': 'Peter Thiel', 'Edward Bulwer Lytton, Baron Lytton': 'Edward Bulwer-Lytton', 'Various authors': 'Vários autores',
    'Lygia Bojunga Nunes': 'Lygia Bojunga', 'Pamela L. Travers': 'P. L. Travers', 'Francis de Sales': 'São Francisco de Sales',
    'Christopher Columbus': 'Cristóvão Colombo', 'Richard Yancey': 'Rick Yancey', 'P.-J. Proudhon': 'Pierre-Joseph Proudhon',
    'Hubert Selby, Jr': 'Hubert Selby Jr.', 'Mário Quintana': 'Mario Quintana',
    'Iosif Samuilovič Šklovskij': 'Carl Sagan', 'Salgado Maranhao': 'Salgado Maranhão', 'Anonymous': 'Autor desconhecido',
}


def ler_correcoes():
    """Correções feitas à mão, por código da obra (ver o cabeçalho do arquivo)."""
    todas = {}
    for linha in (AQUI / 'correcoes_livros.txt').read_text('utf-8').splitlines():
        if linha.strip() and not linha.startswith('#'):
            p = [c.strip() for c in linha.split('|')]
            if p[0] in todas:
                raise SystemExit(f'correção repetida: {p[0]}')
            todas[p[0]] = p[1:] + [''] * (7 - len(p))
    return todas


def sem_artigo(titulo):
    return chave(re.sub(r'^(o|a|os|as|um|uma)\s+', '', titulo, flags=re.I))


def nota_edicao(e):
    """Prefere edição brasileira (ISBN 85/65), com capa e título bem escrito."""
    isbns = e.get('isbn_13', []) + e.get('isbn_10', [])
    br = any(re.match(r'(978)?(85|65)', i.replace('-', '')) for i in isbns)
    t = e.get('title', '')
    acento = any(ord(c) > 127 for c in t)
    grito = t.isupper()
    estranho = bool(re.search(r'[\(\[/=]|box|cole[cç]|kit |bolso', t, re.I))
    return (br, not estranho and 'graphic novel' not in str(e).lower() and 'quadrinhos' not in str(e).lower(), not grito, acento, -len(t))


def melhor_edicao(obra):
    dados = baixar(f"{OL}{obra['key']}/editions.json?limit=300")
    boas = [
        e for e in (dados or {}).get('entries', [])
        if any(l.get('key') == '/languages/por' for l in e.get('languages', []))
        and [c for c in e.get('covers', []) if c and c > 0] and e.get('title')
    ]
    if not boas:
        return None
    e = max(boas, key=nota_edicao)
    return limpar_titulo(e['title']), next(c for c in e['covers'] if c and c > 0), nota_edicao(e)[0]


def classificar(assuntos, autor=''):
    todos = assuntos
    assuntos = [a for a in assuntos if not MISTURADO.search(a)]
    if not assuntos:
        return None
    nao = sum(bool(E_NAO_FICCAO.search(a)) for a in todos)
    fic = sum(bool(E_FICCAO.search(a)) for a in assuntos)
    forma = votos(FORMAS, assuntos)
    infantil = sum(bool(INFANTIL.search(a)) for a in assuntos)
    if forma[0] >= 3 or (forma[0] and forma[0] >= fic and not nao):
        genero, tema, idade = forma[2:]
    elif fic > nao:
        v = votos(FICCAO, assuntos)
        # um voto solto não basta para tirar o livro de "Romance"
        genero, tema, idade = v[2:] if v[0] >= 2 or (v[0] and fic <= 3) else ('Romance', None, '14')
    else:
        v = votos(NAO_FICCAO, assuntos)
        if not v[0]:
            return None
        genero, tema, idade = v[2:]
    texto = ' | '.join(todos)
    bem_infantil = infantil >= 2 and infantil / len(assuntos) >= 0.12 and fic > nao and genero not in ('Suspense', 'Terror', 'Teatro')
    if bem_infantil and not JOVEM.search(texto) and not PESADO.search(texto):
        idade = '10'
        genero = 'Infantil' if genero == 'Romance' else genero
    elif PESADO.search(texto) and idade != '18':
        idade = '16'
    for minima, autores in IDADE_POR_AUTOR.items():
        if chave(autor) in {chave(a) for a in autores}:
            idade = max(idade if idade != 'L' else '0', minima)
    return genero, tema, idade


def ler_quadrinhos():
    """Mangás e HQs são escolhidos à mão: a base mistura muito esse assunto."""
    for linha in (AQUI / 'mangas_e_hqs.txt').read_text('utf-8').splitlines():
        if linha.strip() and not linha.startswith('#'):
            p = linha.split('|')
            yield p[0], p[1], p[2], int(p[3]), p[4], p[5] if len(p) > 5 else p[1], p[6] if len(p) > 6 else None


EXTRAS = re.compile(r'colou?ring|companion|box|novel|\bart\b|poster|calendar|notebook|journal|guide|databook|'
                    r'character|sketch|anime|movie|sticker|cookbook|diary|noir|how to|quiz|trivia|unofficial', re.I)


def capa_quadrinho(item):
    """Capa do volume 1 (ou do menor volume que tiver capa)."""
    _, _, autor, _, _, busca, capa = item
    if capa == '-':
        return None
    if capa:  # escolhida à mão na lista (número da capa na Open Library)
        return 1, 0, 0, int(capa), f'C{capa}'
    limpo = re.sub(r'[^\w\s]', ' ', busca)
    nome = re.sub(r'[^\w\s]', ' ', autor).split()[-1]
    docs = []
    # 1ª busca por título e autor; a 2ª, mais solta, acha grafias diferentes do nome
    for q in (f'title:({limpo}) author:({nome})', f'{limpo} {nome}', f'title:"{limpo}"'):
        p = urllib.parse.urlencode(dict(q=q, limit=60, fields='key,title,author_name,cover_i,readinglog_count'))
        docs = (baixar(f'{OL}/search.json?{p}') or {}).get('docs', [])
        achou = escolher_volume(docs, busca, nome)
        if achou:
            return achou
        # mangá registrado em japonês: a série que mais aparece, no volume 1
        if item[0] == 'M' and q.startswith(limpo):
            serie = {}
            for d in docs:
                m = re.fullmatch(r'([^\x00-\x7f][^0-9]*?)\s*0*(\d+)', d.get('title', '').strip())
                if m and (d.get('cover_i') or 0) > 0:
                    serie.setdefault(m[1].strip(), []).append((int(m[2]), 0, 0, d['cover_i'], d['key']))
            if serie:
                volumes = max(serie.values(), key=len)
                if len(volumes) >= 3 and min(volumes)[0] == 1:
                    return min(volumes)
    return None


def escolher_volume(docs, busca, nome):
    opcoes = []
    for d in docs:
        t = d.get('title', '')
        base = chave(re.sub(r'^the ', '', t, flags=re.I))
        if chave(nome)[:4] not in chave(' '.join(d.get('author_name') or [])):
            continue
        if not d.get('cover_i') or d['cover_i'] < 0 or EXTRAS.search(t.replace(busca, '')):
            continue
        if not base.startswith(chave(re.sub(r'^the ', '', busca, flags=re.I))):
            continue
        resto = re.sub(re.escape(busca), '', t, flags=re.I)
        n = re.search(r'\d+', resto)
        volume = int(n.group()) if n else 1.5  # sem número: pode ser qualquer volume
        opcoes.append((volume, -(d.get('readinglog_count') or 0), len(t), d['cover_i'], d['key']))
    return min(opcoes) if opcoes else None


def sql(v):
    return 'null' if v is None else str(v) if isinstance(v, int) else "'" + v.replace("'", "''") + "'"


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    # o que já existe no acervo não entra de novo
    vistos, pagina = set(), 1
    while True:
        with urllib.request.urlopen(f'{API_ENTRELINHAS}?porPagina=48&pagina={pagina}', timeout=30) as r:
            d = json.load(r)
        vistos |= {chave(l['titulo']) for l in d['livros'] if not l['codigo_acervo'].startswith('OL-')}
        if pagina >= d['totalPaginas']:
            break
        pagina += 1
    print('já no acervo:', len(vistos))

    obras = {}
    campos = 'key,title,author_name,first_publish_year,readinglog_count,subject'
    for q, maximo in BUSCAS:
        for inicio in range(0, maximo, 100):
            p = urllib.parse.urlencode(dict(q=q, sort='readinglog', limit=100, offset=inicio, fields=campos))
            docs = (baixar(f'{OL}/search.json?{p}') or {}).get('docs', [])
            for d in docs:
                obras.setdefault(d['key'], d)
            if len(docs) < 100:
                break
    candidatas = []
    for o in obras.values():
        assuntos = o.get('subject') or []
        if not o.get('author_name') or PROIBIDOS.search(' '.join(assuntos)):
            continue
        tipo = classificar(assuntos, o['author_name'][0])
        if tipo:
            candidatas.append((o, tipo))
    print('obras:', len(obras), 'candidatas:', len(candidatas))

    with ThreadPoolExecutor(3) as ex:
        edicoes = list(ex.map(lambda c: melhor_edicao(c[0]), candidatas))

    linhas, sem_capa = [], []
    quadrinhos = list(ler_quadrinhos())
    autores_hq = {chave(q[2]) for q in quadrinhos} - {chave('Neil Gaiman'), chave('Joe Hill'), chave('Ziraldo'), chave('Dav Pilkey')}
    with ThreadPoolExecutor(3) as ex:
        capas = list(ex.map(capa_quadrinho, quadrinhos))
    for (tipo, titulo, autor, ano, idade, *_), c in zip(quadrinhos, capas):
        if not c:
            sem_capa.append(titulo)
            continue
        print(f'  {titulo}: volume {c[0]}')
        linhas.append((
            f'OL-{tipo}-' + c[4].split('/')[-1], titulo, autor, ano, 'Mangá' if tipo == 'M' else 'HQ', None, idade,
            f'https://covers.openlibrary.org/b/id/{c[3]}-L.jpg',
        ))
    total_hq = len(linhas)
    print('mangás e HQs:', total_hq, '| sem capa, ficaram de fora:', ', '.join(sem_capa))
    correcoes, usadas, deixados, por_autor = ler_correcoes(), set(), 0, set()
    for (o, (genero, tema, idade)), ed in zip(candidatas, edicoes):
        codigo = o['key'].split('/')[-1]
        fix = correcoes.get(codigo, [''] * 6)
        usadas.add(codigo)
        if fix[0] == '-':
            deixados += 1
            continue
        if not ed or not ed[0] or len(linhas) - total_hq >= META:
            continue
        titulo, capa, _ = ed
        autor = o['author_name'][0].strip().rstrip('.') if not re.search(r'[A-Z]\.$', o['author_name'][0]) else o['author_name'][0]
        autor = fix[2] or AUTORES.get(autor, autor)
        titulo, capa = fix[1] or arrumar_titulo(titulo), fix[0] or capa
        latino = all(ord(c) < 0x250 or 0x2000 <= ord(c) < 0x2070 for c in titulo + autor)
        if '[' in autor or chave(titulo) in vistos or len(titulo) > 200 or not latino or chave(autor) in autores_hq:
            continue
        if (sem_artigo(titulo), chave(autor)) in por_autor:  # "Manifesto" e "O Manifesto" do mesmo autor
            continue
        por_autor.add((sem_artigo(titulo), chave(autor)))
        vistos.add(chave(titulo))
        ano = int(fix[3]) if fix[3] else o.get('first_publish_year')
        if fix[4]:
            genero, _, tema = fix[4].partition('/')
            tema = tema or None
        idade = fix[5] or idade
        linhas.append((
            'OL-' + codigo, titulo, autor[:150],
            ano if ano and 1000 <= ano <= 2100 else None, genero, tema, idade,
            f'https://covers.openlibrary.org/b/id/{capa}-L.jpg',
        ))

    print('deixados de fora à mão:', deixados, '| correções sem livro:', ', '.join(set(correcoes) - usadas) or 'nenhuma')

    cab = """-- =====================================================================
-- SEED · CATÁLOGO ABERTO (fichas de livros em português, com capa)
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_catalogo.py. Não edite à mão.
-- Fonte: Open Library. Só a ficha do livro: o texto não fica no acervo.
-- A classificação etária é estimada pelo assunto; a equipe pode corrigir
-- no painel. Rodar de novo não altera nem duplica o que já existe.
-- Para desfazer (apaga também notas e resenhas desses livros):
--   delete from livros where codigo_acervo like 'OL-%';
-- =====================================================================
insert into livros (codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url) values
"""
    corpo = ',\n'.join('  (' + ', '.join(sql(v) for v in l) + ')' for l in linhas)
    SAIDA.write_text(cab + corpo + '\non conflict (codigo_acervo) do nothing;\n', 'utf-8')
    print('livros no arquivo:', len(linhas))


if __name__ == '__main__':
    main()
