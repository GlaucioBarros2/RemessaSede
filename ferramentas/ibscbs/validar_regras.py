#!/usr/bin/env python3
"""Valida o arquivo de regras NCM -> cClassTrib devolvido pela contabilidade.

Uso:
  python validar_regras.py regras.csv tabela_oficial.csv [--data AAAA-MM-DD] [--saida ok.csv]

regras.csv (separador ';', 1 linha por NCM/periodo):
  ncm;cClassTrib;dIni;dFim;base_legal;observacao
tabela_oficial.csv (exportada da IT 2025.002 vigente; separador ';'):
  cClassTrib;CST;dIniVig;dFimVig        (dFimVig vazio = sem fim)
Datas aceitas: dd/mm/aaaa ou aaaa-mm-dd.
"""
import argparse, csv, sys
from datetime import date, datetime

def dt(s, padrao=None):
    s = (s or '').strip()
    if not s:
        return padrao
    for f in ('%d/%m/%Y', '%Y-%m-%d'):
        try:
            return datetime.strptime(s, f).date()
        except ValueError:
            pass
    raise ValueError('data invalida: %r' % s)

def ler(path):
    with open(path, newline='', encoding='utf-8-sig') as f:
        return list(csv.DictReader(f, delimiter=';'))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('regras'); ap.add_argument('oficial')
    ap.add_argument('--data', help='data de emissao a testar (cobertura por NCM)')
    ap.add_argument('--saida', help='grava CSV so com as linhas sem erro')
    a = ap.parse_args()

    of = {}
    for r in ler(a.oficial):
        of[r['cClassTrib'].strip()] = (r['CST'].strip(), dt(r['dIniVig'], date.min), dt(r['dFimVig'], date.max))

    erros, ok, por_ncm = [], [], {}
    for n, r in enumerate(ler(a.regras), start=2):
        ncm, cc = r['ncm'].strip(), r['cClassTrib'].strip()
        try:
            ini, fim = dt(r['dIni'], date.min), dt(r['dFim'], date.max)
        except ValueError as e:
            erros.append((n, ncm, str(e))); continue
        e = []
        if not (ncm.isdigit() and len(ncm) == 8): e.append('NCM deve ter 8 digitos')
        if not (cc.isdigit() and len(cc) == 6): e.append('cClassTrib deve ter 6 digitos')
        elif cc not in of: e.append('cClassTrib inexistente na tabela oficial')
        else:
            cst, oi, of_ = of[cc]
            if cc[:3] != cst: e.append('3 primeiros digitos (%s) diferem do CST oficial (%s)' % (cc[:3], cst))
            if ini < oi or fim > of_:
                e.append('periodo %s..%s fora da vigencia oficial %s..%s' % (ini, fim, oi, of_ if of_ != date.max else 'sem fim'))
        if ini > fim: e.append('dIni maior que dFim')
        if e:
            erros.append((n, ncm, '; '.join(e)))
        else:
            ok.append(r); por_ncm.setdefault(ncm, []).append((ini, fim, n))

    for ncm, ps in por_ncm.items():          # sobreposicao de periodos no mesmo NCM
        ps.sort()
        for (i1, f1, l1), (i2, f2, l2) in zip(ps, ps[1:]):
            if i2 <= f1:
                erros.append((l2, ncm, 'periodo sobrepoe a linha %d' % l1))
    if a.data:
        d = dt(a.data)
        for ncm, ps in por_ncm.items():
            if not any(i <= d <= f for i, f, _ in ps):
                erros.append((0, ncm, 'sem regra vigente em %s' % d))

    for n, ncm, m in erros:
        print('linha %s  NCM %s: %s' % (n or '-', ncm, m))
    print('\n%d regra(s) valida(s), %d problema(s).' % (len(ok), len(erros)))
    if a.saida:
        bad = {n for n, _, _ in erros}
        with open(a.saida, 'w', newline='', encoding='utf-8') as f:
            w = csv.DictWriter(f, fieldnames=list(ok[0].keys()) if ok else ['ncm'], delimiter=';')
            w.writeheader()
            for r in ok: w.writerow(r)
    sys.exit(1 if erros else 0)

if __name__ == '__main__':
    main()
