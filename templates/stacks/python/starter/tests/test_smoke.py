from __MODULE__ import greet


def test_greet():
    assert greet("world") == "hello, world"
