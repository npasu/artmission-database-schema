BEGIN;

CREATE TYPE Account_type AS ENUM ('USER', 'ADMIN');

CREATE SEQUENCE Account_seq;
CREATE TABLE Account (
	Account_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'ACC_' || LPAD(nextval('Account_seq')::TEXT, 10, '0'),
	Account_type Account_type NOT NULL,
	Fname VARCHAR(45) NOT NULL,
	Lname VARCHAR(45) NOT NULL,
	Password VARCHAR(45) NOT NULL CHECK (length(Password) >= 8),
	Email VARCHAR(45) UNIQUE NOT NULL,
	Phone_number CHAR(10) NOT NULL
);

CREATE TABLE Admin (
	Admin_id VARCHAR(16) PRIMARY KEY NOT NULL REFERENCES Account(Account_id) ON DELETE RESTRICT
);

CREATE TYPE User_type AS ENUM ('ARTIST', 'CUSTOMER');

CREATE TABLE Usert (
	User_id VARCHAR(16) PRIMARY KEY NOT NULL REFERENCES Account(Account_id) ON DELETE RESTRICT,
	User_type User_type NOT NULL,
	Bank_name VARCHAR(45) NOT NULL,
	Bank_account_number VARCHAR(16) NOT NULL
);

CREATE TABLE Customer (
	Customer_id VARCHAR(16) PRIMARY KEY NOT NULL REFERENCES Usert(User_id) ON DELETE RESTRICT
);

CREATE TABLE Artist (
	Artist_id VARCHAR(16) PRIMARY KEY NOT NULL REFERENCES Usert(User_id) ON DELETE RESTRICT,
	Artist_description VARCHAR(255),
	Review_score DECIMAL(2, 1) DEFAULT NULL -- INFO: updated via trigger
);

CREATE TYPE Report_type AS ENUM ('ARTIST_ISSUE', 'CUSTOMER_ISSUE','PAYMENT_ISSUE', 'WEBSITE_ISSUE', 'OTHER');

CREATE SEQUENCE Report_seq;
CREATE TABLE Report (
	Report_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'REP_' || LPAD(nextval('Report_seq')::TEXT, 10, '0'),
	Problem_type Report_type NOT NULL DEFAULT 'OTHER',
	Report_description VARCHAR(255) NOT NULL,

	Reporter_user_id VARCHAR(16) NOT NULL REFERENCES Usert(User_id) ON DELETE RESTRICT,
	-- INFO: Reported_user_id can be null if user report the system, not the person
	Reported_user_id VARCHAR(16) REFERENCES Usert(User_id) ON DELETE RESTRICT,

	CONSTRAINT chk_no_self_report CHECK (Reporter_user_id != Reported_user_id)
);

CREATE SEQUENCE Art_category_seq;
CREATE TABLE Art_category (
	Category_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'CAT_' || LPAD(nextval('Art_category_seq')::TEXT, 10, '0'),
	Label VARCHAR(255) UNIQUE NOT NULL
);

CREATE SEQUENCE Art_style_seq;
CREATE TABLE Art_style (
	Style_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'STY_' || LPAD(nextval('Art_style_seq')::TEXT, 10, '0'),
	Label VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE Works_in (
	Artist_id VARCHAR(16) NOT NULL REFERENCES Artist(Artist_id) ON DELETE RESTRICT,
	Category_id VARCHAR(16) NOT NULL REFERENCES Art_category(Category_id) ON DELETE CASCADE,

	PRIMARY KEY (Artist_id, Category_id)
);

CREATE TABLE Specializes_in (
	Artist_id VARCHAR(16) NOT NULL REFERENCES Artist(Artist_id) ON DELETE RESTRICT,
	Style_id VARCHAR(16) NOT NULL REFERENCES Art_style(Style_id) ON DELETE CASCADE,

	PRIMARY KEY (Artist_id, Style_id)
);

CREATE SEQUENCE Artwork_seq;
CREATE TABLE Artwork (
	Artwork_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'ARTW_' || LPAD(nextval('Artwork_seq')::TEXT, 10, '0'),
	Artwork_name VARCHAR(45) NOT NULL,
	Artwork_description TEXT,
	Is_sample BOOLEAN NOT NULL,

	Artist_id VARCHAR(16) NOT NULL REFERENCES Artist(Artist_id) ON DELETE RESTRICT,
	Category_id VARCHAR(16) REFERENCES Art_category(Category_id) ON DELETE SET NULL
);

CREATE TABLE Depicts (
	Artwork_id VARCHAR(16) NOT NULL REFERENCES Artwork(Artwork_id) ON DELETE CASCADE,
	Style_id VARCHAR(16) NOT NULL REFERENCES Art_style(Style_id) ON DELETE CASCADE,

	PRIMARY KEY (Artwork_id, Style_id)
);

CREATE TABLE Image (
	Artwork_id VARCHAR(16) NOT NULL REFERENCES Artwork(Artwork_id) ON DELETE CASCADE,
	Original_image_url TEXT NOT NULL,
	Preview_image_url TEXT NOT NULL,

	PRIMARY KEY (Artwork_id, Original_image_url)
);

CREATE SEQUENCE Chat_seq;
CREATE TABLE Chat (
	Chat_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'CHAT_' || LPAD(nextval('Chat_seq')::TEXT, 10, '0'),
	Customer_id VARCHAR(16) NOT NULL REFERENCES Customer(Customer_id) ON DELETE RESTRICT,
	Artist_id VARCHAR(16) NOT NULL REFERENCES Artist(Artist_id) ON DELETE RESTRICT,

	UNIQUE (Customer_id, Artist_id)
);

CREATE SEQUENCE Message_seq;
CREATE TABLE Message (
	Message_id VARCHAR(16) NOT NULL DEFAULT 'MSG_' || LPAD(nextval('Message_seq')::TEXT, 10, '0'),
	Chat_id VARCHAR(16) NOT NULL REFERENCES Chat(Chat_id) ON DELETE CASCADE,
    Text_message TEXT NOT NULL,
	Sender_id VARCHAR(16) NOT NULL REFERENCES Usert(User_id) ON DELETE RESTRICT,
	Sent_time TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	Is_read BOOLEAN NOT NULL DEFAULT FALSE,

	PRIMARY KEY (Message_id, Chat_id)
);

CREATE TYPE Order_status AS ENUM ('PENDING', 'PAID', 'SUCCESS', 'FAIL');

CREATE SEQUENCE Order_seq;
CREATE TABLE Ordert (
	Order_id VARCHAR(16) PRIMARY KEY NOT NULL DEFAULT 'ORD_' || LPAD(nextval('Order_seq')::TEXT, 10, '0'),
	Order_description TEXT,
	Order_timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	Status Order_status NOT NULL DEFAULT 'PENDING',
	Review_score INTEGER CHECK (Review_score IS NULL OR Review_score BETWEEN 1 AND 5),
	Review_description TEXT,
	Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),

	Customer_id VARCHAR(16) NOT NULL REFERENCES Customer(Customer_id) ON DELETE RESTRICT,
	Artist_id VARCHAR(16) NOT NULL REFERENCES Artist(Artist_id) ON DELETE RESTRICT,
	Artwork_id VARCHAR(16) REFERENCES Artwork(Artwork_id) ON DELETE SET NULL
	-- INFO: Maybe add trigger to validate artist_id == artwork.artist_id if artwork_id IS NOT NULL
);

CREATE TYPE Transaction_type AS ENUM ('GET_PAID', 'PAY_TO');

CREATE SEQUENCE Transaction_seq;
CREATE TABLE Transaction (
	Transaction_id VARCHAR(16) NOT NULL DEFAULT 'TRAN_' || LPAD(nextval('Transaction_seq')::TEXT, 10, '0'),
	Order_id VARCHAR(16) NOT NULL REFERENCES Ordert(Order_id) ON DELETE RESTRICT,
	Transaction_timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	Transaction_type Transaction_type NOT NULL,
	User_id VARCHAR(16) NOT NULL REFERENCES Usert(User_id) ON DELETE RESTRICT,

	PRIMARY KEY (Transaction_id, Order_id)
);

COMMIT;