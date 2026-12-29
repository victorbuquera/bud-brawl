import os

caminho = ARGUMENTS.pop("godot_cpp", os.environ.get("GODOT_CPP", "G:/godot-dev/godot-cpp"))
ARGUMENTS.setdefault("api_version", "4.8")
ARGUMENTS.setdefault("build_profile", File("native/perfil.json").abspath)

env = SConscript(caminho + "/SConstruct")
env.Append(CPPPATH=["native/src"])

lib = env.SharedLibrary(
    "bin/libbud_brawl{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
    Glob("native/src/*.cpp"),
)
Default(lib)
