--1)
SELECT st.stor_id , st.stor_name , SUM(ti.price * qty) as chiffre_affaire
FROM stores st
INNER JOIN salesdetail sd ON st.stor_id = sd.stor_id
INNER JOIN titles ti ON sd.title_id = ti.title_id
GROUP BY st.stor_id, st.stor_name
ORDER BY st.stor_name ASC;

--2)
SELECT st.stor_id , st.stor_name , SUM(ti.price * qty) as chiffre_affaire
FROM stores st
INNER JOIN salesdetail sd ON st.stor_id = sd.stor_id
INNER JOIN titles ti ON sd.title_id = ti.title_id
GROUP BY st.stor_id, st.stor_name
ORDER BY 3 DESC;

--3)
SELECT ti.title_id , ti.title , ti.type , ti.price , pu.pub_name
FROM titles ti
INNER JOIN publishers pu ON ti.pub_id = pu.pub_id
WHERE ti.price > 20
ORDER BY ti.type;

-- Pas compris du coup la difference
--4)
SELECT ti.title_id , ti.title , ti.type , ti.price , aut.au_lname
FROM titles ti
LEFT JOIN titleauthor tiAu ON tiAu.title_id = ti.title_id
LEFT JOIN authors aut ON tiAu.au_id = aut.au_id
WHERE ti.price > 20
ORDER BY ti.type;

--5)

SELECT aut.city FROM authors aut WHERE aut.state = 'CA' AND aut.city IS NOT NULL

UNION

SELECT pu.city FROM publishers pu WHERE pu.state = 'CA' AND pu.city IS NOT NULL

EXCEPT

SELECT st.city  FROM stores st WHERE st.state = 'CA';

--6)
SELECT aut.au_id , aut.au_lname , aut.au_fname, COUNT(tiAu.title_id) as nb_livre
FROM authors aut
LEFT JOIN titleauthor tiAu ON aut.au_id = tiAu.au_id
LEFT JOIN titles ti ON ti.title_id = tiAu.title_id AND ti.price > 20
GROUP BY aut.au_id , aut.au_lname, aut.au_fname
ORDER BY 3 DESC, aut.au_lname;

--2.H.II
--1)
SELECT aut.au_lname , aut.au_fname , aut.address , aut.state , aut.city , aut.country , ti.title_id , COALESCE(ti.title ,'aucun livre') as titre
FROM authors aut
LEFT JOIN titleauthor tiAu ON aut.au_id = tiAu.au_id
LEFT JOIN titles ti ON ti.title_id = tiAu.title_id
ORDER BY ti.title;





