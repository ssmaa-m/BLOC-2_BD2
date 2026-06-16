
--1)
SELECT AVG(ti.price) as prix_moyen
FROM titles ti
INNER JOIN publishers pu ON ti.pub_id = pu.pub_id
WHERE pu.pub_name = 'Algodata Infosystems' AND ti.price IS NOT NULL;

--2)
SELECT aut.au_lname , aut.au_fname , AVG(ti.price) as prix_moyen
FROM authors aut
INNER JOIN titleauthor tiAu ON aut.au_id = tiAu.au_id
INNER JOIN titles ti ON tiAu.title_id = ti.title_id
WHERE ti.price IS NOT NULL
GROUP BY aut.au_id , aut.au_lname, aut.au_fname;
-- id aussi au cas ou deux auteur on le meme nom

--3)
SELECT ti.price , COUNT(DISTINCT tiAu.au_id) nb_auteur
FROM publishers pu
INNER JOIN titles ti ON pu.pub_id = ti.pub_id
INNER JOIN titleauthor tiAu ON ti.title_id = tiAu.title_id
WHERE pu.pub_name = 'Algodata Infosystems' AND ti.price IS NOT NULL
GROUP BY ti.title , ti.price;

--4)
SELECT ti.title , ti.price , COUNT(DISTINCT sd.stor_id)
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
GROUP BY ti.title, ti.price;

--5)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
GROUP BY ti.title_id, ti.title
HAVING COUNT(DISTINCT sd.stor_id) > 1;

--6)
SELECT ti.type , COUNT(ti.title_id) as nb_total_livre , AVG(ti.price) as prix_moyen
FROM titles ti
WHERE ti.type IS NOT NULL
GROUP BY ti.type;

--7)
SELECT ti.title_id , ti.total_sales , SUM(sd.qty) as total_sales_qty
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
GROUP BY ti.title_id, ti.total_sales;

--8)
SELECT ti.title_id , ti.total_sales , SUM(sd.qty) as total_sales_qty
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
GROUP BY ti.title_id, ti.total_sales
HAVING COALESCE(ti.total_sales,0) <> COALESCE(SUM(sd.qty),0);
-- evite les cas ou un livre n'as jamais ete vendu donc SUM(sd.qty) = NULL

--9)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN titleauthor tiAu ON ti.title_id = tiAu.title_id
GROUP BY ti.title_id, ti.title
HAVING COUNT(DISTINCT tiAu.au_id) >= 3;

--10)
-- voir video presentation 3







