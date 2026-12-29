#include "horda.h"

#include <gdextension_interface.h>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>

using namespace godot;

static void iniciar(ModuleInitializationLevel nivel) {
	if (nivel == MODULE_INITIALIZATION_LEVEL_SCENE)
		GDREGISTER_CLASS(Horda);
}

static void encerrar(ModuleInitializationLevel) {}

extern "C" GDExtensionBool GDE_EXPORT bud_brawl_init(GDExtensionInterfaceGetProcAddress endereco, GDExtensionClassLibraryPtr biblioteca, GDExtensionInitialization *saida) {
	GDExtensionBinding::InitObject init(endereco, biblioteca, saida);
	init.register_initializer(iniciar);
	init.register_terminator(encerrar);
	init.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return init.init();
}
