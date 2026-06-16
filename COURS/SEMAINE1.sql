
--1)
SELECT aut.au_id ,aut.au_lname , aut.au_fname
FROM authors aut
WHERE aut.city = 'Oakland';

--2)
SELECT aut.au_id , aut.au_lname , aut.au_fname , aut.address
FROM authors aut
WHERE aut.au_fname SIMILAR TO '[aA]%';

--3)
SELECT aut.au_id , aut.au_lname , aut.address , aut.city , aut.state , aut.country
FROM authors aut
WHERE aut.phone IS NULL;

--4)
SELECT aut.au_id , aut.au_fname , aut.au_lname
FROM authors aut
WHERE aut.state = 'CA' AND aut.phone NOT LIKE '415%';

--5)
SELECT aut.au_id , aut.au_lname , aut.au_fname
FROM authors aut
WHERE aut.country IN ('BEL','NDL','LUX');

--6)
SELECT DISTINCT pu.pub_id
FROM publishers pu
JOIN titles ti ON pu.pub_id = ti.pub_id
WHERE ti.type = 'psychology';

--7)
SELECT DISTINCT ti.pub_id
FROM titles ti
WHERE ti.type = 'psychology' AND (ti.price NOT BETWEEN '10' AND '25');

--8)
SELECT DISTINCT aut.city
FROM authors aut
WHERE aut.state = 'CA' AND (aut.au_fname = 'Albert' OR aut.au_lname LIKE '%er');

--9)
SELECT aut.state , aut.country
FROM authors aut
WHERE aut.state IS NOT NULL AND aut.country <> 'USA';

--10)
SELECT DISTINCT ti.type
FROM titles ti
WHERE ti.price < 15 AND ti.price IS NOT NULL;