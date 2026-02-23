import logging
import os

_LOG_LEVEL = os.getenv('LOG_LEVEL', 'INFO')

LOGGER = logging.getLogger(__package__)
LOGGER.setLevel(_LOG_LEVEL)
_FORMATTER = logging.Formatter('%(asctime)s - %(levelname)s - %(message)s')

_FILE_HANDLER = logging.FileHandler("mongo_metrics.log")
_FILE_HANDLER.setLevel(_LOG_LEVEL)
_FILE_HANDLER.setFormatter(_FORMATTER)
LOGGER.addHandler(_FILE_HANDLER)

_STREAM_HANDLER = logging.StreamHandler()
_STREAM_HANDLER.setFormatter(_FORMATTER)
_STREAM_HANDLER.setLevel(_LOG_LEVEL)
LOGGER.addHandler(_STREAM_HANDLER)
