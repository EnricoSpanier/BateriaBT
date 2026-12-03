import bateria_bt as b


def test_consulta_ao_explorer_so_quando_a_barra_muda(monkeypatch):
    calls = []
    monkeypatch.setattr(b, "_widgets_button_uia", lambda tb: calls.append(tb) or (10, 20))
    monkeypatch.setattr(b, "_wb_cache", None)
    t = [1000.0]
    monkeypatch.setattr(b.time, "monotonic", lambda: t[0])
    assert b.widgets_button(1, ("barra",)) == (10, 20)
    t[0] += 10
    assert b.widgets_button(1, ("barra",)) == (10, 20)
    assert len(calls) == 1          # mesma barra, dentro do prazo: usa o guardado
    b.widgets_button(1, ("barra mudou",))
    assert len(calls) == 2          # barra mudou: consulta de novo
    t[0] += 31
    b.widgets_button(1, ("barra mudou",))
    assert len(calls) == 3          # passou do prazo (o texto do clima pode ter crescido)
