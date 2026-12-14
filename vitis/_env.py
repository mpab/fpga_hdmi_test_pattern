import importlib.util
import pathlib

MB_WORKSPACE_ROOT = pathlib.Path(pathlib.Path(__file__).resolve().parent.parent).as_posix()
env_py = pathlib.Path(MB_WORKSPACE_ROOT) / ".env" / "env.py"
spec = importlib.util.spec_from_file_location("env", env_py)
env = importlib.util.module_from_spec(spec)
spec.loader.exec_module(env)
# re-export
for name, value in vars(env).items():
    if name.startswith("MB_"):
        globals()[name] = value
