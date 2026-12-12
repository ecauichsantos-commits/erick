PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS usuarios (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    usuario TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    rol TEXT NOT NULL DEFAULT 'CAJERO' CHECK (rol IN ('ADMIN', 'CAJERO')),
    activo INTEGER NOT NULL DEFAULT 1 CHECK (activo IN (0, 1))
);

CREATE TABLE IF NOT EXISTS clientes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    telefono TEXT
);

CREATE TABLE IF NOT EXISTS tipos_envase (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    precio_importe DECIMAL(10, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS productos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_barras TEXT UNIQUE,
    nombre TEXT NOT NULL,
    precio_compra DECIMAL(10, 2) NOT NULL DEFAULT 0,
    precio_venta DECIMAL(10, 2) NOT NULL,
    stock_actual INTEGER NOT NULL DEFAULT 0,
    requiere_envase INTEGER NOT NULL DEFAULT 0 CHECK (requiere_envase IN (0, 1)),
    id_tipo_envase INTEGER,
    FOREIGN KEY (id_tipo_envase) REFERENCES tipos_envase(id)
);

CREATE TABLE IF NOT EXISTS ventas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fecha_hora TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente INTEGER,
    id_usuario INTEGER,
    total DECIMAL(10, 2) NOT NULL,
    metodo_pago TEXT NOT NULL DEFAULT 'EFECTIVO' CHECK (metodo_pago IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA')),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id),
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id)
);

CREATE TABLE IF NOT EXISTS detalle_venta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_venta INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES ventas(id),
    FOREIGN KEY (id_producto) REFERENCES productos(id)
);

CREATE TABLE IF NOT EXISTS movimientos_envase (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER NOT NULL,
    id_tipo_envase INTEGER NOT NULL,
    id_venta INTEGER,
    tipo_movimiento TEXT NOT NULL CHECK (tipo_movimiento IN ('PRESTAMO', 'DEVOLUCION')),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    fecha TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id),
    FOREIGN KEY (id_tipo_envase) REFERENCES tipos_envase(id),
    FOREIGN KEY (id_venta) REFERENCES ventas(id)
);

CREATE TABLE IF NOT EXISTS mobiliario (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    stock_total INTEGER NOT NULL CHECK (stock_total >= 0),
    estado TEXT NOT NULL DEFAULT 'DISPONIBLE'
);

CREATE TABLE IF NOT EXISTS prestamos_mobiliario (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER NOT NULL,
    fecha_salida TEXT NOT NULL,
    fecha_compromiso_devolucion TEXT NOT NULL,
    fecha_devolucion_real TEXT,
    estatus TEXT NOT NULL DEFAULT 'ACTIVO',
    notas TEXT,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id)
);

CREATE TABLE IF NOT EXISTS detalle_prestamo_mobiliario (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_prestamo INTEGER NOT NULL,
    id_mobiliario INTEGER NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    FOREIGN KEY (id_prestamo) REFERENCES prestamos_mobiliario(id),
    FOREIGN KEY (id_mobiliario) REFERENCES mobiliario(id)
);
