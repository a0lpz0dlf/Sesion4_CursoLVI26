<?php
/*
 * Entrada directa a la base de datos de la plataforma.
 *
 * Adminer pide normalmente motor, servidor, usuario, contraseña y base de datos.
 * Para que en la práctica se abra directamente en las tablas, este complemento
 * rellena esos datos por ti cuando entras en http://localhost:8081 sin identificarte.
 *
 * SOLO PARA LA PRÁCTICA: cualquiera que abra la dirección entra en la base de datos.
 * En una instalación real este fichero no debe existir.
 */
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'GET' && !isset($_GET['username']) && !isset($_GET['file'])) {
	$_POST['auth'] = array(
		'driver'   => 'pgsql',
		'server'   => getenv('ADMINER_DEFAULT_SERVER') ?: 'timescale-db',
		'username' => getenv('BD_USUARIO') ?: 'orion',
		'password' => getenv('BD_CLAVE') ?: 'orion',
		'db'       => getenv('BD_NOMBRE') ?: 'orion',
	);
}

class PlataformaEntradaDirecta {
}

return new PlataformaEntradaDirecta;
