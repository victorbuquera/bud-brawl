class_name Medidor
extends RefCounted

const JANELA := 600

var _quadros := PackedFloat32Array()
var _cpp := PackedFloat32Array()
var _i := 0


func zerar() -> void:
	_quadros.clear()
	_cpp.clear()
	_i = 0


func registrar(quadro_ms: float, cpp_ms: float) -> void:
	if _quadros.size() < JANELA:
		_quadros.append(quadro_ms)
		_cpp.append(cpp_ms)
	else:
		_quadros[_i] = quadro_ms
		_cpp[_i] = cpp_ms
		_i = (_i + 1) % JANELA


## "fps_1pc" é o FPS médio do 1% de quadros mais lentos.
func resumo() -> Dictionary:
	var n := _quadros.size()
	if n == 0:
		return { "fps": 0.0, "fps_1pc": 0.0, "pior_ms": 0.0, "cpp_ms": 0.0 }
	var ordenados := _quadros.duplicate()
	ordenados.sort()
	var soma := 0.0
	var soma_cpp := 0.0
	for k in n:
		soma += _quadros[k]
		soma_cpp += _cpp[k]
	var lentos := maxi(1, n / 100)
	var soma_lentos := 0.0
	for k in lentos:
		soma_lentos += ordenados[n - 1 - k]
	return {
		"fps": 1000.0 * n / soma,
		"fps_1pc": 1000.0 * lentos / soma_lentos,
		"pior_ms": ordenados[n - 1],
		"cpp_ms": soma_cpp / n,
	}
