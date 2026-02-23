import re


def load_pem_file_to_pem_list(filename):
    """
    Converts a text file which may contain several PEM strings into a list of PEM strings.
    """
    pem_text = open(filename, 'r').read()
    return pem_text_to_pem_list(pem_text)


_PEM_RE = re.compile('-+?BEGIN .+?-+?.+?-+?END .+?-+', re.DOTALL)


def pem_text_to_pem_list(pem_chain_text):
    """
    Separates a string with multiple PEMs into a list of single PEM strings.
    """
    pem_list = [c.group() for c in _PEM_RE.finditer(pem_chain_text)]
    return pem_list
