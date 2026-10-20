BEGIN;

-- 9 Create Index
CREATE INDEX category ON Artwork USING HASH (Category_id);
CREATE INDEX idx_style ON Depicts USING HASH (Style_id);


-- 10 Store Procedure

-- 10.1 finish_order
CREATE or  REPLACE PROCEDURE finish_order(
	p_order_id VARCHAR(16),
	p_artwork_id VARCHAR(16)
)
LANGUAGE plpgsql
AS 
$$
DECLARE
	v_artist_id VARCHAR(16);
BEGIN
	SELECT Artist_id INTO v_artist_id
	FROM Ordert
	WHERE p_order_id = Order_id;
	
	-- Update order
	UPDATE Ordert
	SET Status = 'SUCCESS', Artwork_id = p_artwork_id
	WHERE Order_id = p_order_id;

	-- Record transaction to Artist
	INSERT INTO Transaction(Order_id, Transaction_timestamp, Transaction_type, User_id)
	VALUES(p_order_id, NOW(), 'GET_PAID', v_artist_id);
END;
$$;

-- 10.2 create_artwork
CREATE OR REPLACE PROCEDURE create_artwork(
    p_art_id VARCHAR(16),
    p_art_name VARCHAR(45),
    p_art_desc TEXT,
    p_is_sample BOOLEAN,
    p_artist_id VARCHAR(16),
    p_category_id VARCHAR(16),
    p_ori_url TEXT,
    p_pre_url TEXT
)
LANGUAGE plpgsql
AS 
$$
BEGIN
	-- Create Artwork
	INSERT INTO Artwork ( Artwork_id, Artwork_name, Artwork_description, Is_sample, Artist_id, Category_id )
	VALUES ( p_art_id, p_art_name, p_art_desc, p_is_sample, p_artist_id, p_category_id );
	
	-- Update First Image
	INSERT INTO Image ( Artwork_id, Original_image_url, Preview_image_url )
	VALUES ( p_art_id, p_ori_url, p_pre_url );
END;
$$;


-- 11 Store Function

-- 11.1 get_top_aoty
CREATE OR REPLACE FUNCTION get_top_aoty (target_year INT) 
RETURNS TABLE ( 
    out_artist_id VARCHAR, 
    out_first_name VARCHAR, 
    out_last_name VARCHAR
) 
LANGUAGE plpgsql
AS 
$$ 
BEGIN 
    RETURN QUERY 
    SELECT 
        art.Artist_id, 
        acc.Fname, 
        acc.Lname 
    FROM Artist art
    JOIN Account acc ON art.Artist_id = acc.Account_id 
    WHERE art.Artist_id IN ( 
        SELECT o.Artist_id
        FROM Ordert o
        WHERE o.Status = 'SUCCESS'
        	AND EXTRACT(YEAR FROM o.order_timestamp) = target_year
        GROUP BY o.Artist_id
        ORDER BY SUM(o.Price) DESC, COUNT(o.Order_id) DESC 
        LIMIT 10 
    )
    ORDER BY (
		SELECT SUM(Price) 
		FROM Ordert 
		WHERE Artist_id = art.Artist_id
	) DESC;
END; 
$$;

-- 11.2 get_popular_style
CREATE OR REPLACE FUNCTION get_popular_style() 
RETURNS TABLE ( style_name VARCHAR ) 
LANGUAGE plpgsql
AS 
$$ 
BEGIN 
    RETURN QUERY 
    SELECT 
        Art_style.Label
    FROM Art_style
	WHERE Art_style.Style_id IN (
		SELECT Style_id
		FROM Depicts
		GROUP BY Style_id
		ORDER BY COUNT (Artwork_id) DESC
		LIMIT 3
	);
END; 
$$;

-- 12 Trigger

-- 12.1 Prevent_duplicate_review_per_order
CREATE OR REPLACE FUNCTION prevent_duplicate_review_per_order()
RETURNS TRIGGER 
AS 
$$
BEGIN
    -- Validation: No duplicate review
    IF TG_OP = 'UPDATE' AND OLD.Review_score IS NOT NULL AND NEW.Review_score IS NOT NULL THEN
        RAISE EXCEPTION 'Constraint Violation: This order (ID: %) has already been reviewed.', NEW.Order_id;
    END IF;

    -- Calculation: update artist's review score 
    UPDATE Artist
    SET Review_score = (
        SELECT ROUND(AVG(Review_score)::NUMERIC, 1)
        FROM Ordert
        WHERE Artist_id = NEW.Artist_id
            AND Review_score IS NOT NULL
    )
    WHERE Artist_id = NEW.Artist_id;

    RETURN NEW;
END;
$$ 
LANGUAGE plpgsql;

CREATE TRIGGER trg_review_validation_and_sync
AFTER INSERT OR UPDATE OF Review_score ON Ordert
FOR EACH ROW
WHEN (NEW.Review_score IS NOT NULL) 
EXECUTE FUNCTION prevent_duplicate_review_per_order();

-- 12.2 validate_order_artwork_artist
CREATE OR REPLACE FUNCTION validate_order_artwork_artist()
RETURNS TRIGGER 
AS 
$$
DECLARE
    actual_artwork_artist VARCHAR(16);
BEGIN
    IF NEW.Artwork_id IS NOT NULL THEN
        SELECT Artist_id INTO actual_artwork_artist
        FROM Artwork
        WHERE Artwork_id = NEW.Artwork_id;

        IF actual_artwork_artist != NEW.Artist_id THEN
            RAISE EXCEPTION 'Artist Mismatch: Artwork % belongs to artist %, but this order is assigned to artist %', 
                NEW.Artwork_id, actual_artwork_artist, NEW.Artist_id;
        END IF;
        
    END IF;

    RETURN NEW;
END;
$$ 
LANGUAGE plpgsql;

CREATE TRIGGER trg_check_artwork_artist_match
BEFORE INSERT OR UPDATE OF Artwork_id ON Ordert
FOR EACH ROW
EXECUTE FUNCTION validate_order_artwork_artist();

COMMIT;