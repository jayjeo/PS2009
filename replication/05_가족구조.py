# -*- coding: utf-8 -*-
"""거대 가족의 결합 구조 — 논문 <부표 1>

가족 하나를 무방향 그래프로 보고 다음을 산출한다.
  · 교량(bridge) 수와 그 비중
  · 교량 하나를 끊었을 때의 두 성분 크기. a + b = N 이 항상 성립하므로
    a^2 + b^2 을 최소화하는 간선이 곧 가장 균형에 가까운 분할이다.
  · 교량 전량을 제거했을 때 남는 최대 성분(2-edge-connected 코어)
  · 절단점 하나를 제거했을 때의 성분 구성. 성분이 여럿으로 갈라지므로
    분해 정도는 sum(a_i^2) 으로 잰다. N^2 으로 나누면 0에 가까울수록
    잘게 쪼개졌다는 뜻이 된다.

입력  hsk_node_families.dta, hsk_families_detail.dta
출력  family_structure.csv
"""
import pandas as pd
import networkx as nx
import pyreadstat

TOP_N = 30

nodes, _ = pyreadstat.read_dta("hsk_node_families.dta")
edges, _ = pyreadstat.read_dta("hsk_families_detail.dta")
sizes = nodes.groupby("syntheticID").size().sort_values(ascending=False)


def family_graph(sid):
    e = edges[edges.syntheticID == sid]
    g = nx.Graph()
    g.add_nodes_from(nodes[nodes.syntheticID == sid].HSK)
    g.add_edges_from(zip(e.HS_old, e.HS_new))
    g.remove_edges_from(nx.selfloop_edges(g))
    return g


def best_edge_cut(g, bridges):
    """a^2 + b^2 을 최소화하는 교량. 동률이면 코드 사전순으로 앞선 것."""
    best = None
    for u, v in bridges:
        g.remove_edge(u, v)
        comp = sorted((len(c) for c in nx.connected_components(g)), reverse=True)
        g.add_edge(u, v)
        score = sum(x * x for x in comp)
        key = (score, min(u, v), max(u, v))
        if best is None or key < best[0]:
            best = (key, comp[0], comp[1] if len(comp) > 1 else 0, u, v)
    return best


def best_node_cut(g, points):
    """sum(a_i^2) 을 최소화하는 절단점."""
    best = None
    for w in sorted(points):
        h = g.copy()
        h.remove_node(w)
        comp = sorted((len(c) for c in nx.connected_components(h)), reverse=True)
        score = sum(x * x for x in comp)
        if best is None or (score, w) < (best[0], best[1]):
            best = (score, w, comp[0], len(comp))
    return best


rows = []
for sid in sizes.index[:TOP_N]:
    g = family_graph(sid)
    n, m = g.number_of_nodes(), g.number_of_edges()
    bridges = list(nx.bridges(g))
    points = list(nx.articulation_points(g))

    if bridges:
        key, a, b, u, v = best_edge_cut(g, bridges)
        edge_score, cut = key[0], f"{u}-{v}"
    else:
        edge_score, a, b, cut = n * n, 0, 0, "없음"

    stripped = g.copy()
    stripped.remove_edges_from(bridges)
    comp = sorted((len(c) for c in nx.connected_components(stripped)), reverse=True)
    core = comp[0]
    hanging = sum(1 for x in comp if x == 1)

    if points:
        node_score, w, largest, pieces = best_node_cut(g, points)
    else:
        node_score, w, largest, pieces = n * n, "없음", 0, 0

    rows.append({
        "합성품목번호": int(sid),
        "HSK 수": n,
        "간선 수": m,
        "절단 간선": cut,
        "절단 후 성분1": a,
        "절단 후 성분2": b,
        "분해지수(간선)": round(edge_score / (n * n), 3),
        "교량 수": len(bridges),
        "교량 비중(%)": round(len(bridges) / m * 100, 1) if m else 0.0,
        "코어 크기": core,
        "코어 비중(%)": round(core / n * 100, 1),
        "단일연결 노드 수": hanging,
        "절단점 수": len(points),
        "최적 절단점": w,
        "절단점 제거후 성분수": pieces,
        "절단점 제거후 최대성분": largest,
        "분해지수(절단점)": round(node_score / (n * n), 3),
    })

table = pd.DataFrame(rows)
table.to_csv("family_structure.csv", index=False, encoding="utf-8-sig")

for r in rows:
    assert r["절단 간선"] == "없음" or r["절단 후 성분1"] + r["절단 후 성분2"] == r["HSK 수"]

print(table.to_string(index=False))
print()
print("분해지수 중앙값  간선 절단 {:.3f}  /  절단점 제거 {:.3f}".format(
    table["분해지수(간선)"].median(), table["분해지수(절단점)"].median()))
