-- room_types
CREATE TABLE room_types (
  id SERIAL PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  capacity INT NOT NULL,
  price_per_night NUMERIC(10,2) NOT NULL,
  description TEXT
);

-- rooms
CREATE TABLE rooms (
  id SERIAL PRIMARY KEY,
  room_number VARCHAR(10) UNIQUE NOT NULL,
  room_type_id INT NOT NULL REFERENCES room_types(id) ON DELETE RESTRICT,
  status VARCHAR(20) NOT NULL DEFAULT 'available' -- available, occupied, maintenance
);

-- customers
CREATE TABLE customers (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) UNIQUE,
  phone VARCHAR(20),
  created_at TIMESTAMP DEFAULT NOW()
);

-- bookings
CREATE TABLE bookings (
  id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(id) ON DELETE SET NULL,
  room_id INT REFERENCES rooms(id) ON DELETE SET NULL,
  checkin_date DATE NOT NULL,
  checkout_date DATE NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'booked', -- booked, checked_in, checked_out, cancelled
  total_price NUMERIC(10,2),
  created_at TIMESTAMP DEFAULT NOW()
);

-- payments
CREATE TABLE payments (
  id SERIAL PRIMARY KEY,
  booking_id INT REFERENCES bookings(id) ON DELETE CASCADE,
  amount NUMERIC(10,2) NOT NULL,
  method VARCHAR(50),
  status VARCHAR(20),
  paid_at TIMESTAMP
);

-- useful index for availability checks
CREATE INDEX idx_bookings_room_dates ON bookings(room_id, checkin_date, checkout_date);


SELECT r.id, r.room_number, rt.name AS room_type, rt.price_per_night
FROM rooms r
JOIN room_types rt ON r.room_type_id = rt.id
WHERE rt.id = 2
  AND NOT EXISTS (
    SELECT 1 FROM bookings b
    WHERE b.room_id = r.id
      AND b.status != 'cancelled'
      AND b.checkin_date < '2025-10-12'
      AND b.checkout_date > '2025-10-10'
  );
