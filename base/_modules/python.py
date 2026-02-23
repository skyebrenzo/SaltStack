def find_module(mod):
    from imp import find_module
    try:
        op = find_module(mod)
        return True
    except ImportError:
        return False
