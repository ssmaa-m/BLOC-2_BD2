
--1)
SELECT ti.title_id , ti.title
FROM publishers pu , titles ti
WHERE pu.pub_id = ti.pub_id AND
      pu.pub_name = 'Algodata Infosystems' AND
      ti.price = (SELECT MAX(ti2.price)
                  FROM titles ti2
                  WHERE ti2.pub_id = pu.pub_id);

--2)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
GROUP BY ti.title_id, ti.title
HAVING COUNT(DISTINCT sd.stor_id) > 1;

--3)
SELECT ti.title_id , ti.title
FROM titles ti
WHERE ti.price > (SELECT 1.5*AVG(ti2.price) as prix_moyen
                  FROM titles ti2
                  WHERE ti2.type = ti.type);

--4)
SELECT DISTINCT aut.au_id , aut.au_lname , aut.au_fname
FROM authors aut , titleauthor tiAu
WHERE aut.au_id = tiAu.au_id AND
      tiAu.title_id IN (SELECT ti.title_id
                        FROM titles ti , publishers pu
                        WHERE ti.pub_id = pu.pub_id AND
                              pu.state = aut.state);

--5)
SELECT pu.pub_id , pu.pub_name
FROM publishers pu
WHERE pu.pub_id NOT IN (SELECT ti.pub_id
                        FROM titles ti );

--6)
SELECT pu.pub_id , pu.pub_name
FROM publishers pu
INNER JOIN titles ti ON pu.pub_id = ti.pub_id
GROUP BY pu.pub_id, pu.pub_name
HAVING COUNT(ti.title_id) >= ALL (SELECT COUNT(ti2.title_id)
                                FROM titles ti2
                                --Nombre de livre pour chaque EDITEUR d'ou le groupeBy
                                GROUP BY ti2.pub_id);

--7)
SELECT pu.pub_id , pu.pub_name
FROM publishers pu
WHERE pu.pub_id NOT IN (SELECT ti.pub_id
                        FROM titles ti
                        INNER JOIN salesdetail sd ON ti.title_id = sd.title_id);


--8)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN  titleauthor tiAu ON tiAu.title_id = ti.title_id
INNER JOIN authors aut ON tiAu.au_id = aut.au_id
INNER JOIN publishers pu ON ti.pub_id = pu.pub_id
WHERE aut.state = 'CA' AND pu.state = 'CA' AND ti.title_id NOT IN (SELECT sd.title_id
                                                                    FROM salesdetail sd
                                                                    INNER JOIN stores st ON sd.stor_id = st.stor_id
                                                                    WHERE st.state != 'CA' AND st.state IS NOT NULL);
--9)
SELECT ti.title_id, ti.title
FROM titles ti
INNER JOIN salesdetail sd ON ti.title_id = sd.title_id
INNER JOIN sales sl ON sl.ord_num = sd.ord_num
WHERE sl.date = (SELECT MAX(sl1.date)
                 FROM sales sl1);

--10)
--ON RECUPERE TOUS LES LIVRE QUE BOOKBEAT A VENDU
WITH LivresBookbeat AS (
    SELECT DISTINCT sd.title_id
    FROM salesdetail sd
    INNER JOIN stores st ON sd.stor_id = st.stor_id
    WHERE st.stor_name = 'Bookbeat'
)

--ON SELECTIONNE TOUS LES MAGASIN
SELECT st1.stor_id , st1.stor_name
FROM stores st1
WHERE NOT EXISTS (
    SELECT  lb.title_id
    FROM LivresBookbeat lb
    WHERE lb.title_id NOT IN (
        SELECT sd2.title_id
        FROM salesdetail sd2
        WHERE  sd2.stor_id = st1.stor_id
        )
);

--11)
SELECT DISTINCT aut.city
FROM authors aut
WHERE aut.state = 'CA' AND
      aut.city IS NOT NULL AND
      aut.city NOT IN (SELECT st.city
                      FROM stores st
                      WHERE st.state = 'CA' AND
                            st.city IS NOT NULL);

--12)

SELECT pu.pub_id , pu.pub_name , pu.city
FROM publishers pu
WHERE pu.city IN (
                   SELECT aut.city
                   FROM authors aut
                   GROUP BY aut.city
                   HAVING COUNT(*) >= ALL (SELECT COUNT(*)
                                               FROM authors aut
                                               GROUP BY city));

--13)
SELECT ti.title
FROM titles ti
WHERE ti.title_id NOT IN (SELECT tiAu.title_id
                          FROM titleauthor tiAu
                          INNER JOIN authors aut ON tiAu.au_id = aut.au_id
                          WHERE aut.state != 'CA' AND aut.state IS NOT NULL);

--14)
SELECT ti.title_id , ti.title
FROM titles ti
WHERE title_id NOT IN (SELECT ti.title_id
                   FROM titleauthor tiAu
                   INNER JOIN authors aut ON tiAu.au_id = aut.au_id
                   WHERE aut.state = 'CA' AND aut.state IS NOT NULL);

--15)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN titleauthor tiAu ON ti.title_id = tiAu.title_id
GROUP BY ti.title_id, ti.title
HAVING COUNT(DISTINCT tiAu.au_id) = 1;

--16)
SELECT ti.title_id , ti.title
FROM titles ti
INNER JOIN titleauthor tiAu ON ti.title_id = tiAu.title_id
INNER JOIN authors aut ON tiAu.au_id = aut.au_id
WHERE aut.state = 'CA'
GROUP BY ti.title_id, ti.title
HAVING COUNT(DISTINCT tiAu.au_id) = 1;



