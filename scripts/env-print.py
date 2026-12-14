import importlib.util
import pathlib

env_py = pathlib.Path(__file__).resolve().parent.parent / ".env" / "env.py"
spec = importlib.util.spec_from_file_location("env", env_py)
env = importlib.util.module_from_spec(spec)
spec.loader.exec_module(env)

for name, value in vars(env).items():
    if name.startswith("MB_"):
        print(f"{name} {value}")
