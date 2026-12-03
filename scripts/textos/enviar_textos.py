# =====================================================================
# ENVIAR TEXTOS — manda os JSONs para o bucket "textos" do Supabase e
# preenche livros.arquivo_texto (aí o botão "Ler agora" aparece no site)
# Uso:
#   export SUPABASE_URL=https://xxxx.supabase.co
#   export SUPABASE_SERVICE_ROLE_KEY=...   # chave SECRETA: só no seu computador
#   python3 enviar_textos.py saida            # todos
#   python3 enviar_textos.py saida ENT-0003   # só alguns
# Antes de enviar, junta parágrafos partidos na troca de página da
# Wikisource e ignora textos muito curtos (provável erro de extração).
# =====================================================================
import json, os, re, sys, urllib.request

SB = os.environ['SUPABASE_URL'].rstrip('/')
CHAVE = os.environ['SUPABASE_SERVICE_ROLE_KEY']
CAB = {'apikey': CHAVE, 'Authorization': f'Bearer {CHAVE}'}
FIM = re.compile(r'[.!?…:;»"”)\]—–-]\s*$')
MINIMO = 3000  # caracteres


def costurar(blocos):
    saida = []
    for tipo, texto in blocos:
        if saida and tipo == 'p' and saida[-1][0] == 'p' and texto[:1].islower() and not FIM.search(saida[-1][1]):
            saida[-1] = ['p', saida[-1][1].rstrip() + ' ' + texto.lstrip()]
        else:
            saida.append([tipo, texto])
    return saida


def pedir(url, dados=None, metodo='GET', extra=None):
    req = urllib.request.Request(url, data=dados, method=metodo, headers={**CAB, **(extra or {})})
    return urllib.request.urlopen(req, timeout=120).read()


def main():
    pasta, so = sys.argv[1], set(sys.argv[2:])
    for nome in sorted(os.listdir(pasta)):
        if not nome.endswith('.json') or (so and nome[:-5] not in so):
            continue
        d = json.load(open(os.path.join(pasta, nome), encoding='utf-8'))
        for c in d['capitulos']:
            c['blocos'] = costurar(c['blocos'])
        d['capitulos'] = [c for c in d['capitulos'] if c['blocos']]
        total = sum(len(b[1]) for c in d['capitulos'] for b in c['blocos'])
        if total < MINIMO:
            print('PULADO (texto curto demais)', nome, total)
            continue
        corpo = json.dumps(d, ensure_ascii=False, separators=(',', ':')).encode()
        pedir(f'{SB}/storage/v1/object/textos/{nome}', corpo, 'POST',
              {'Content-Type': 'application/json', 'x-upsert': 'true', 'cache-control': '3600'})
        pedir(f"{SB}/rest/v1/livros?id=eq.{int(d['livro_id'])}", json.dumps({'arquivo_texto': nome}).encode(), 'PATCH',
              {'Content-Type': 'application/json', 'Prefer': 'return=minimal'})
        print('ok', nome, f'{len(corpo) // 1024} KB')


if __name__ == '__main__':
    main()
