-- Demo market fixtures. Probabilities are illustrative and not live forecasts.
insert into public.markets(id,slug,question,description,category,status,closes_at)
values
('10000000-0000-4000-8000-000000000001','tz-afcon-2027','Will Tanzania reach the AFCON 2027 quarter-finals?','Illustrative demo question. Resolution must use a published tournament result.','Tanzania','open','2027-07-31T23:59:59Z'),
('10000000-0000-4000-8000-000000000002','tz-mobile-money-2026','Will mobile money transactions keep growing in Tanzania this year?','Illustrative demo question; define a reliable official data source before resolution.','Technology','open','2026-12-31T23:59:59Z'),
('10000000-0000-4000-8000-000000000003','tz-shilling-june-2027','Will the Tanzanian shilling strengthen against the US dollar by June 2027?','Illustrative demo question; resolution requires a named exchange-rate source and comparison date.','Economy','open','2027-06-30T23:59:59Z'),
('10000000-0000-4000-8000-000000000004','simba-league-2027','Will Simba SC win the next Mainland Premier League title?','Illustrative demo question resolved from the official league table.','Sports','open','2027-06-30T23:59:59Z'),
('10000000-0000-4000-8000-000000000005','global-ev-sales-2027','Will global electric vehicle sales increase in 2027?','Illustrative demo question; resolution needs a defined global reporting source.','World','open','2027-12-31T23:59:59Z'),
('10000000-0000-4000-8000-000000000006','ai-model-january-2027','Will a major AI model launch before the end of January 2027?','Illustrative demo question; define what qualifies as a major model before resolution.','Technology','open','2027-01-31T23:59:59Z')
on conflict(id) do nothing;

insert into public.market_history(market_id,yes_probability)
values
('10000000-0000-4000-8000-000000000001',0.4200),
('10000000-0000-4000-8000-000000000002',0.7600),
('10000000-0000-4000-8000-000000000003',0.3500),
('10000000-0000-4000-8000-000000000004',0.5100),
('10000000-0000-4000-8000-000000000005',0.6800),
('10000000-0000-4000-8000-000000000006',0.8300);
