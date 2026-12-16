/* Rows with the column names the pipeline produces; 12 rows, so it runs
   as is on the anonymous tier. */
DATA Mixed_Data_ADSTOCK_log;
  length Geo $5 Region $5;
  do g=1 to 3;
    Geo=scan('South East North',g);
    Region=Geo;
    do i=1 to 4;
      Date=21000+i;
      x1=log(8+g+i); x1_A50=log(5+g*i); x1_L1=log(7+i);
      x2=log(12+g);  x2_A50=log(6+i);
      Epsilon=0.01*i; Geo_rand=g*0.8;
      y=10.7+0.15*x1+0.2*x2+Epsilon+Geo_rand;
      output;
    end;
  end;
  drop g i;
RUN;

PROC CONTENTS data=MIXED_DATA_ADSTOCK_LOG out=finalvars(keep=name) nodetails noprint;
RUN;

/* ModelCombinations.sas as it reads today: the first comment is never
   closed, so it runs on to the next comment's closing mark and the WHERE
   sits inside it. */
DATA vars_today;
  set finalvars;

  /*These are variables that will not be used as part of the fixed variables.  They
    are not modeling inputs.

  where lowcase(name) not in ('date','epsilon','geo','geo_rand','region','y');

  /*Since _A** and _L* are added to the end of every variable, if we strip these
    out, it's easy to get a group name.*/
RUN;

/* The same step with the first comment closed. */
DATA vars_closed;
  set finalvars;

  /*These are variables that will not be used as part of the fixed variables.  They
    are not modeling inputs.*/

  where lowcase(name) not in ('date','epsilon','geo','geo_rand','region','y');

  /*Since _A** and _L* are added to the end of every variable, if we strip these
    out, it's easy to get a group name.*/
RUN;

PROC SQL;
  select 'comment left open' as version, count(*) as variables_offered,
         sum(lowcase(name) in ('date','epsilon','geo','geo_rand','region','y')) as non_inputs
    from vars_today
  union all
  select 'comment closed', count(*), sum(lowcase(name) in ('date','epsilon','geo','geo_rand','region','y'))
    from vars_closed;
QUIT;

PROC PRINT data=vars_today noobs; RUN;
