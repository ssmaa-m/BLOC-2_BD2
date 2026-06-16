
--1)
SELECT ti.title_id , ti.title , ti.price , pu.pub_name
FROM titles ti  , publishers pu
WHERE ti.pub_id = pu.pub_id;

--AVEC JOIN

SELECT ti.title_id , ti.title , ti.price , pu.pub_id , pu.pub_name
FROM titles ti
JOIN publishers pu ON ti.pub_id = pu.pub_id;

--2)
SELECT ti.title , ti.price , pu.pub_name
FROM publishers pu , titles ti
WHERE pu.pub_id = ti.pub_id AND ti.type = 'psychology';

-- AVEC JOIN

SELECT ti.title , ti.price , pu.pub_name
FROM titles ti
JOIN publishers pu ON ti.pub_id = pu.pub_id
WHERE ti.type = 'psychology';

--3)
SELECT DISTINCT aut.au_lname , aut.au_fname
FROM authors aut , titleauthor tiAu
WHERE aut.au_id = tiAu.au_id;

--4)
SELECT DISTINCT aut.state
FROM authors aut , titleauthor tiAu
WHERE aut.au_id = tiAu.au_id;

--5)
SELECT DISTINCT st.stor_name , st.stor_address
FROM stores st , sales sl , salesdetail sd
WHERE st.stor_id = sl.stor_id AND
      sd.ord_num = sl.ord_num AND
      sl.date BETWEEN '1991-11-01' AND '1991-11-30';

--6)
SELECT ti.title_id , ti.title
FROM titles ti , publishers pu
WHERE ti.pub_id = pu.pub_id AND
      ti.type = 'psychology' AND
      ti.price < 20 AND
      pu.pub_name NOT LIKE 'Algo%';

--7)
SELECT DISTINCT ti.title_id , ti.title
FROM titles ti , authors aut , titleauthor tiAu
WHERE ti.title_id = tiAu.title_id AND
      aut.au_id   = tiAu.au_id    AND
      aut.state = 'CA';

--8)
SELECT DISTINCT aut.au_id , aut.au_fname , aut.au_lname
FROM authors aut , titleauthor tiAu , titles ti , publishers pu
WHERE aut.au_id   = tiAu.au_id AND
      ti.title_id = tiAu.title_id AND
      ti.pub_id = pu.pub_id AND
      pu.state = 'CA';

--9)
SELECT DISTINCT aut.au_id, aut.au_lname, aut.au_fname
FROM authors aut , titles ti , titleauthor tiAu , publishers pu
WHERE aut.au_id = tiAu.au_id AND
      ti.title_id = tiAu.title_id AND
      ti.pub_id = pu.pub_id AND
      aut.state = pu.state;

--10)
SELECT DISTINCT pu.pub_id , pu.pub_name
FROM publishers pu , titles ti , salesdetail sd , sales sl
WHERE pu.pub_id = ti.pub_id AND
      ti.title_id = sd.title_id AND
      sd.ord_num = sl.ord_num AND
      sl.date BETWEEN '1990-11-01' AND '1991-03-01';

--11)
SELECT DISTINCT st.stor_id , st.stor_name
FROM titles ti , salesdetail sd , stores st
WHERE  ti.title_id = sd.title_id AND
       st.stor_id = sd.stor_id AND
       ti.title SIMILAR TO '%[cC]ook%';

--12)
SELECT  ti1.title_id , ti1.title , ti2.title , ti2.title_id
FROM titles ti1 , titles ti2
WHERE ti1.title_id < ti2.title_id AND
      ti1.pub_id = ti2.pub_id AND
      ti1.pubdate = ti2.pubdate;

--A REVOIR !!!
--13)
SELECT DISTINCT aut.*
FROM authors aut , titleauthor tiAu1 , titleauthor tiAu2 , titles ti1 , titles ti2
WHERE aut.au_id = tiAu1.au_id AND
      aut.au_id = tiAu2.au_id AND
      tiAu1.title_id = ti1.title_id AND
      tiAu2.title_id = ti2.title_id AND
      ti1.title_id <> ti2.title_id AND
      ti1.pub_id <> ti2.pub_id;

--14)
SELECT DISTINCT ti.title_id , ti.title
FROM titles ti , salesdetail sd , sales sl
WHERE ti.title_id = sd.title_id AND
      sl.ord_num = sd.ord_num AND
      ti.pubdate < sl.date;

--15)
SELECT DISTINCT sd.stor_id
FROM salesdetail sd , titles ti , titleauthor tiAu , authors aut
WHERE sd.title_id = ti.title_id AND
      ti.title_id = tiAu.title_id AND
      tiAu.au_id = aut.au_id AND
      aut.au_fname = 'Anne' AND aut.au_lname = 'Ringer';

--16)
SELECT DISTINCT aut.state
FROM authors aut , titleauthor tiAu , titles ti , salesdetail sd , sales sl , stores st
WHERE aut.au_id = tiAu.au_id AND
      tiAu.title_id = ti.title_id AND
      ti.title_id = sd.title_id AND
      sd.ord_num = sl.ord_num AND
      sl.stor_id = st.stor_id AND
      st.state = 'CA' AND sl.date BETWEEN '1991-02-01' AND '1991-02-28';

--17)
SELECT DISTINCT st1.stor_id , st1.stor_name , st2.stor_id , st2.stor_name
FROM stores st1 , salesdetail sd1 , titles ti1 , titleauthor tiAu1 ,
     stores st2 , salesdetail sd2 , titles ti2 , titleauthor tiAu2
WHERE st1.stor_id = sd1.stor_id AND
      sd1.title_id = ti1.title_id AND
      tiAu1.title_id = ti1.title_id AND
      st2.stor_id = sd2.stor_id AND
      sd2.title_id = ti2.title_id AND
      tiAu2.title_id = ti2.title_id AND
      st1.stor_id < st2.stor_id AND
      st1.state = st2.state AND
      tiAu1.au_id = tiAu2.au_id;

--18)
SELECT tiAu1.au_id , tiAu2.au_id
FROM titleauthor tiAu1 , titleauthor tiAu2 , titles ti
WHERE tiAu1.title_id = ti.title_id AND
      tiAu2.title_id = ti.title_id AND
      tiAu1.au_id != tiAu2.au_id AND
      tiAu1.title_id = tiAu2.title_id;
