import bateria_bt as b


class FakeWatcher:
    """Imita o DeviceWatcher do WinRT: guarda os callbacks para o teste disparar."""
    def __init__(self):
        self.cb, self.started = {}, False

    def __getattr__(self, name):  # add_added, add_updated, add_removed, add_enumeration_completed
        if name.startswith("add_"):
            return lambda f: self.cb.__setitem__(name[4:], f)
        raise AttributeError(name)

    def start(self):
        self.started = True

    def stop(self):
        self.started = False


def test_avisa_so_depois_da_lista_inicial(monkeypatch):
    fake = FakeWatcher()
    monkeypatch.setattr(b.DeviceInformation, "create_watcher", lambda *a: fake)
    w = b.DeviceWatcher()
    got = []
    w.changed.connect(lambda: got.append(1))
    assert fake.started
    fake.cb["added"](None, None)  # aparelhos que já estavam lá: não é mudança
    assert got == []
    fake.cb["enumeration_completed"](None, None)
    for ev in ("added", "updated", "removed"):
        fake.cb[ev](None, None)
    assert got == [1, 1, 1]
    w.stop()
    assert not fake.started
