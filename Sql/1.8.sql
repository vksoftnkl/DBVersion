ALTER TABLE public.purchases ADD COLUMN IF NOT EXISTS transporter_id INTEGER;
ALTER TABLE public.bank_details ADD COLUMN IF NOT EXISTS upi_qrcode CHARACTER VARYING;
ALTER TABLE public.customers ALTER COLUMN debit_allowed SET DEFAULT NOT NULL;

CREATE TABLE public.compsch_list
(
    comsch_id integer NOT NULL,
    comsch_name character varying COLLATE pg_catalog."default" NOT NULL,
    comsch_begin_date date NOT NULL,
    comsch_end_date date NOT NULL,
    comsch_item_id integer NOT NULL,
    comsch_status boolean,
    CONSTRAINT compsch_list_pkey PRIMARY KEY (comsch_id)
)

TABLESPACE pg_default;

ALTER TABLE public.compsch_list
    OWNER to postgres;
    
CREATE INDEX idx_pos_session_id
    ON public.pos_payment_detail USING btree
    (session_id ASC NULLS LAST)
    TABLESPACE pg_default;    
    
INSERT INTO public.pos_payment_type(
	payment_code, payment_desc, tran_type, created_by, created_on, modified_by, modified_on)
	VALUES ('RECCUST', 'Customer Receipt', 'Receipts', 'VKPOS', NOW(), NULL, NOW());
    
INSERT INTO public.configs(conf_id, conf_name, conf_value) VALUES (77, 'Customer Template', '');
INSERT INTO public.configs(conf_id, conf_name, conf_value) VALUES (78, 'Item Template', '');


UPDATE configs SET conf_value = (
	SELECT CONCAT('Company=', cust_company::text,
			  ';Area=', area_id::text,
			  ';Type=', cust_type::text,
			  ';StateCode=', '33',
			  ';GSTType=', 'UnRegistered',
			  ';CrType=', case when debit_allowed then '1' else '0' end,
			  ';CrDays=', debit_days::text,
			  ';CrLimit=', '',
			  ';BilLimit=', '',
			  ';SMS=', case when overdue_sms then '1' else '0' end,
			  ';OverDue=', case when overdue_billing then '1' else '0' end,
			  ';Freight=', case when freight_charge then '1' else '0' end,
			  ';Loading=', case when cooly then '1' else '0' end,
			  ';Discount=', case when allow_discount then '1' else '0' end,
			  ';Promotion=', case when allow_promotion then '1' else '0' end,
			  ';Loyalty=', case when allow_loyalty then '1' else '0' end,
			  ';PriceLevel=', price_level::text,
			  ';StName=', state_name) FROM customers WHERE cust_id = -1)
WHERE conf_id = 77;

UPDATE configs SET conf_value = (
	SELECT CONCAT('Company=', item_comp_id::text,
			  ';UnitID=', sort_order::text,
			  ';UnitText=', '',
			  ';Batch_Based=', case when batch_based then '1' else '0' end,
			  ';Batch_Config=', batch_config::text,
			  ';Cooly=', case when add_cooly then '1' else '0' end,
			  ';Freight=', case when add_freight then '1' else '0' end,
			  ';Attr_Pur=', case when allow_purchase then '1' else '0' end,
			  ';Attr_Sal=', case when allow_sales then '1' else '0' end,
			  ';Attr_SR=', case when allow_sales_return then '1' else '0' end,
			  ';Attr_Price=', case when price_list then '1' else '0' end,
			  ';Attr_Retail=', case when item_retail_item then '1' else '0' end,
			  ';Attr_NegStk=', case when allow_negative_stock then '1' else '0' end,
			  ';Attr_NegSO=', case when allow_negative_so then '1' else '0' end,
			  ';Attr_Expiry=', expiry_days::text,
			  ';Attr_Promo=', case when allow_promo then '1' else '0' end,
			  ';Attr_Loyalty=', case when allow_loyalty then '1' else '0' end,
			  ';Attr_InclTax=', case when inclusive_tax then '1' else '0' end,
			  ';Attr_Stiker=', case when barcode_sticker then '1' else '0' end,
			  ';Profit_Typ=', profit_type::text,
			  ';Profit_Roff=', profit_roundoff::text) FROM item_master WHERE item_id = -1)
WHERE conf_id = 78;
    
    
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (159, 7, 'Templates', null, true, 6, null, null, false, null);
	

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (160, 159, 'Customer Template', null, true, 1, null, null, false, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (161, 159, 'Item Template', null, true, 2, null, null, false, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (693, $$Till - Cash Payments$$, null, $$SELECT PPD.payment_seq, PPD.payment_date, PPD.amount, PPD.payment_to, EXPL.ledger_ename, PPD.narration, PPD.created_by
	FROM public.pos_payment_detail PPD
		 INNER JOIN public.acc_ledgers EXPL ON EXPL.ledger_code = PPD.payment_ledger
	WHERE PPD.session_id = isession_id AND PPD.tran_type = 'itran_type' AND PPD.status = true
	ORDER BY PPD.payment_date;$$, $$QtRPT$$, null, -1, $$Dont Sort$$, true, $$<?xml version="1.0" encoding="UTF-8"?>
<ui version="4.0">
 <class>Frame</class>
 <widget class="QFrame" name="Frame">
  <property name="windowModality">
   <enum>Qt::ApplicationModal</enum>
  </property>
  <property name="enabled">
   <bool>true</bool>
  </property>
  <property name="geometry">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1006</width>
    <height>328</height>
   </rect>
  </property>
  <property name="sizePolicy">
   <sizepolicy hsizetype="Expanding" vsizetype="Preferred">
    <horstretch>0</horstretch>
    <verstretch>0</verstretch>
   </sizepolicy>
  </property>
  <property name="minimumSize">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="maximumSize">
   <size>
    <width>16777215</width>
    <height>16777215</height>
   </size>
  </property>
  <property name="sizeIncrement">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="baseSize">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="palette">
   <palette>
    <active/>
    <inactive/>
    <disabled/>
   </palette>
  </property>
  <property name="font">
   <font/>
  </property>
  <property name="cursor">
   <cursorShape>ArrowCursor</cursorShape>
  </property>
  <property name="mouseTracking">
   <bool>false</bool>
  </property>
  <property name="tabletTracking">
   <bool>false</bool>
  </property>
  <property name="focusPolicy">
   <enum>Qt::NoFocus</enum>
  </property>
  <property name="contextMenuPolicy">
   <enum>Qt::DefaultContextMenu</enum>
  </property>
  <property name="updatesEnabled">
   <bool>true</bool>
  </property>
  <property name="visible">
   <bool>true</bool>
  </property>
  <property name="acceptDrops">
   <bool>false</bool>
  </property>
  <property name="windowTitle">
   <string>Cash Payments</string>
  </property>
  <property name="windowIconText">
   <string/>
  </property>
  <property name="windowOpacity">
   <double>1.000000000000000</double>
  </property>
  <property name="windowModified">
   <bool>false</bool>
  </property>
  <property name="toolTip">
   <string/>
  </property>
  <property name="toolTipDuration">
   <number>-1</number>
  </property>
  <property name="statusTip">
   <string/>
  </property>
  <property name="whatsThis">
   <string/>
  </property>
  <property name="accessibleName">
   <string/>
  </property>
  <property name="accessibleDescription">
   <string/>
  </property>
  <property name="layoutDirection">
   <enum>Qt::LeftToRight</enum>
  </property>
  <property name="autoFillBackground">
   <bool>false</bool>
  </property>
  <property name="styleSheet">
   <string notr="true"/>
  </property>
  <property name="locale">
   <locale language="English" country="UnitedStates"/>
  </property>
  <property name="windowFilePath">
   <string/>
  </property>
  <property name="inputMethodHints">
   <set>Qt::ImhNone</set>
  </property>
  <property name="frameShape">
   <enum>QFrame::NoFrame</enum>
  </property>
  <property name="frameShadow">
   <enum>QFrame::Plain</enum>
  </property>
  <property name="lineWidth">
   <number>1</number>
  </property>
  <property name="midLineWidth">
   <number>0</number>
  </property>
  <property name="frameRect">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1006</width>
    <height>328</height>
   </rect>
  </property>
  <widget class="QWidget" name="gridLayoutWidget">
   <property name="geometry">
    <rect>
     <x>170</x>
     <y>10</y>
     <width>258</width>
     <height>271</height>
    </rect>
   </property>
   <layout class="QGridLayout" name="MainLayout">
    <property name="spacing">
     <number>0</number>
    </property>
    <item row="0" column="0" colspan="2">
     <widget class="MyTableView" name="tableView">
      <property name="focusPolicy">
       <enum>Qt::StrongFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="alternatingRowColors">
       <bool>true</bool>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::SingleSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectRows</enum>
      </property>
      <property name="sortingEnabled">
       <bool>true</bool>
      </property>
      <property name="grid_id" stdset="0">
       <number>693</number>
      </property>
      <property name="total_table" stdset="0">
       <string>tableTotal</string>
      </property>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>true</bool>
      </attribute>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="QTableWidget" name="tableTotal">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Preferred">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>25</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="focusPolicy">
       <enum>Qt::NoFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true">background:transparent;
font-weight:bold;</string>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="frameShadow">
       <enum>QFrame::Plain</enum>
      </property>
      <property name="lineWidth">
       <number>0</number>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QAbstractScrollArea::AdjustToContentsOnFirstShow</enum>
      </property>
      <property name="editTriggers">
       <set>QAbstractItemView::NoEditTriggers</set>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::NoSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectItems</enum>
      </property>
      <property name="textElideMode">
       <enum>Qt::ElideNone</enum>
      </property>
      <property name="showGrid">
       <bool>false</bool>
      </property>
      <property name="gridStyle">
       <enum>Qt::NoPen</enum>
      </property>
      <property name="cornerButtonEnabled">
       <bool>true</bool>
      </property>
      <property name="rowCount">
       <number>1</number>
      </property>
      <attribute name="horizontalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>true</bool>
      </attribute>
      <attribute name="horizontalHeaderMinimumSectionSize">
       <number>24</number>
      </attribute>
      <attribute name="horizontalHeaderShowSortIndicator" stdset="0">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderDefaultSectionSize">
       <number>21</number>
      </attribute>
      <attribute name="verticalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderMinimumSectionSize">
       <number>20</number>
      </attribute>
      <row>
       <property name="text">
        <string/>
       </property>
      </row>
      <column>
       <property name="text">
        <string/>
       </property>
      </column>
      <item row="0" column="0">
       <property name="text">
        <string/>
       </property>
      </item>
     </widget>
    </item>
   </layout>
  </widget>
 </widget>
 <customwidgets>
  <customwidget>
   <class>MyTableView</class>
   <extends>QTableView</extends>
   <header>mytableview.h</header>
  </customwidget>
 </customwidgets>
 <tabstops>
  <tabstop>tableView</tabstop>
 </tabstops>
 <resources/>
 <connections/>
</ui>
$$);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	1,	$$DateTime$$,	$$Date$$,	18.84,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	2,	$$NumericTS$$,	$$Amount$$,	13.85,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	3,	$$Text$$,	$$Type$$,	12.88,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	4,	$$Text$$,	$$Description$$,	23.68,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	5,	$$Text$$,	$$Remarks$$,	17.73,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	693,	6,	$$Text$$,	$$By$$,	12.74,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (694, $$Till - Tender Detail$$, null, $$SELECT TD.voucher_no, TD.voucher_refno, LED.ledger_ename, TD.tender_amount, TD.surcharge_perc, TD.surcharge_amount, TD.card_no, USR.user_name
	FROM public.acc_tender_detail TD
		 INNER JOIN public.acc_ledgers LED ON LED.ledger_code = TD.voucher_ledger
		 INNER JOIN public.users_list USR ON USR.user_id = TD.user_id
 	WHERE TD.acc_year = 'iacc_year' AND TD.session_id = isession_id AND TD.tender_id = itender_id AND TD.status = true
ORDER BY TD.voucher_no;$$, $$QtRPT$$, null, -1, $$Dont Sort$$, true, $$<?xml version="1.0" encoding="UTF-8"?>
<ui version="4.0">
 <class>Frame</class>
 <widget class="QFrame" name="Frame">
  <property name="windowModality">
   <enum>Qt::ApplicationModal</enum>
  </property>
  <property name="enabled">
   <bool>true</bool>
  </property>
  <property name="geometry">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1006</width>
    <height>328</height>
   </rect>
  </property>
  <property name="sizePolicy">
   <sizepolicy hsizetype="Expanding" vsizetype="Preferred">
    <horstretch>0</horstretch>
    <verstretch>0</verstretch>
   </sizepolicy>
  </property>
  <property name="minimumSize">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="maximumSize">
   <size>
    <width>16777215</width>
    <height>16777215</height>
   </size>
  </property>
  <property name="sizeIncrement">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="baseSize">
   <size>
    <width>0</width>
    <height>0</height>
   </size>
  </property>
  <property name="palette">
   <palette>
    <active/>
    <inactive/>
    <disabled/>
   </palette>
  </property>
  <property name="font">
   <font/>
  </property>
  <property name="cursor">
   <cursorShape>ArrowCursor</cursorShape>
  </property>
  <property name="mouseTracking">
   <bool>false</bool>
  </property>
  <property name="tabletTracking">
   <bool>false</bool>
  </property>
  <property name="focusPolicy">
   <enum>Qt::NoFocus</enum>
  </property>
  <property name="contextMenuPolicy">
   <enum>Qt::DefaultContextMenu</enum>
  </property>
  <property name="updatesEnabled">
   <bool>true</bool>
  </property>
  <property name="visible">
   <bool>true</bool>
  </property>
  <property name="acceptDrops">
   <bool>false</bool>
  </property>
  <property name="windowTitle">
   <string>Tender Detail</string>
  </property>
  <property name="windowIconText">
   <string/>
  </property>
  <property name="windowOpacity">
   <double>1.000000000000000</double>
  </property>
  <property name="windowModified">
   <bool>false</bool>
  </property>
  <property name="toolTip">
   <string/>
  </property>
  <property name="toolTipDuration">
   <number>-1</number>
  </property>
  <property name="statusTip">
   <string/>
  </property>
  <property name="whatsThis">
   <string/>
  </property>
  <property name="accessibleName">
   <string/>
  </property>
  <property name="accessibleDescription">
   <string/>
  </property>
  <property name="layoutDirection">
   <enum>Qt::LeftToRight</enum>
  </property>
  <property name="autoFillBackground">
   <bool>false</bool>
  </property>
  <property name="styleSheet">
   <string notr="true"/>
  </property>
  <property name="locale">
   <locale language="English" country="UnitedStates"/>
  </property>
  <property name="windowFilePath">
   <string/>
  </property>
  <property name="inputMethodHints">
   <set>Qt::ImhNone</set>
  </property>
  <property name="frameShape">
   <enum>QFrame::NoFrame</enum>
  </property>
  <property name="frameShadow">
   <enum>QFrame::Plain</enum>
  </property>
  <property name="lineWidth">
   <number>1</number>
  </property>
  <property name="midLineWidth">
   <number>0</number>
  </property>
  <property name="frameRect">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1006</width>
    <height>328</height>
   </rect>
  </property>
  <widget class="QWidget" name="gridLayoutWidget">
   <property name="geometry">
    <rect>
     <x>170</x>
     <y>10</y>
     <width>284</width>
     <height>271</height>
    </rect>
   </property>
   <layout class="QGridLayout" name="MainLayout">
    <property name="leftMargin">
     <number>0</number>
    </property>
    <property name="topMargin">
     <number>0</number>
    </property>
    <property name="rightMargin">
     <number>0</number>
    </property>
    <property name="bottomMargin">
     <number>5</number>
    </property>
    <property name="spacing">
     <number>0</number>
    </property>
    <item row="0" column="0" colspan="2">
     <widget class="MyTableView" name="tableView">
      <property name="focusPolicy">
       <enum>Qt::StrongFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="alternatingRowColors">
       <bool>true</bool>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::SingleSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectRows</enum>
      </property>
      <property name="sortingEnabled">
       <bool>true</bool>
      </property>
      <property name="grid_id" stdset="0">
       <number>694</number>
      </property>
      <property name="total_table" stdset="0">
       <string>tableTotal</string>
      </property>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>true</bool>
      </attribute>
     </widget>
    </item>
    <item row="1" column="0" colspan="2">
     <widget class="QLabel" name="label">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Preferred" vsizetype="Preferred">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="font">
       <font>
        <pointsize>21</pointsize>
        <weight>75</weight>
        <bold>true</bold>
       </font>
      </property>
      <property name="styleSheet">
       <string notr="true">padding-right: 10px;</string>
      </property>
      <property name="text">
       <string>itender_amount</string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="input_parameter" stdset="0">
       <string>itender_amount</string>
      </property>
     </widget>
    </item>
   </layout>
  </widget>
  <widget class="QTableWidget" name="tableTotal">
   <property name="geometry">
    <rect>
     <x>510</x>
     <y>90</y>
     <width>238</width>
     <height>64</height>
    </rect>
   </property>
   <property name="sizePolicy">
    <sizepolicy hsizetype="Expanding" vsizetype="Minimum">
     <horstretch>0</horstretch>
     <verstretch>0</verstretch>
    </sizepolicy>
   </property>
   <property name="minimumSize">
    <size>
     <width>0</width>
     <height>25</height>
    </size>
   </property>
   <property name="maximumSize">
    <size>
     <width>16777215</width>
     <height>16777215</height>
    </size>
   </property>
   <property name="focusPolicy">
    <enum>Qt::NoFocus</enum>
   </property>
   <property name="styleSheet">
    <string notr="true">background:transparent;
font-weight:bold;</string>
   </property>
   <property name="frameShape">
    <enum>QFrame::NoFrame</enum>
   </property>
   <property name="frameShadow">
    <enum>QFrame::Plain</enum>
   </property>
   <property name="lineWidth">
    <number>0</number>
   </property>
   <property name="verticalScrollBarPolicy">
    <enum>Qt::ScrollBarAlwaysOff</enum>
   </property>
   <property name="horizontalScrollBarPolicy">
    <enum>Qt::ScrollBarAlwaysOff</enum>
   </property>
   <property name="sizeAdjustPolicy">
    <enum>QAbstractScrollArea::AdjustToContents</enum>
   </property>
   <property name="editTriggers">
    <set>QAbstractItemView::NoEditTriggers</set>
   </property>
   <property name="selectionMode">
    <enum>QAbstractItemView::NoSelection</enum>
   </property>
   <property name="selectionBehavior">
    <enum>QAbstractItemView::SelectItems</enum>
   </property>
   <property name="textElideMode">
    <enum>Qt::ElideNone</enum>
   </property>
   <property name="showGrid">
    <bool>false</bool>
   </property>
   <property name="gridStyle">
    <enum>Qt::NoPen</enum>
   </property>
   <property name="cornerButtonEnabled">
    <bool>true</bool>
   </property>
   <property name="rowCount">
    <number>1</number>
   </property>
   <attribute name="horizontalHeaderVisible">
    <bool>false</bool>
   </attribute>
   <attribute name="horizontalHeaderDefaultSectionSize">
    <number>100</number>
   </attribute>
   <attribute name="horizontalHeaderHighlightSections">
    <bool>true</bool>
   </attribute>
   <attribute name="horizontalHeaderMinimumSectionSize">
    <number>24</number>
   </attribute>
   <attribute name="horizontalHeaderShowSortIndicator" stdset="0">
    <bool>false</bool>
   </attribute>
   <attribute name="horizontalHeaderStretchLastSection">
    <bool>false</bool>
   </attribute>
   <attribute name="verticalHeaderVisible">
    <bool>false</bool>
   </attribute>
   <attribute name="verticalHeaderDefaultSectionSize">
    <number>21</number>
   </attribute>
   <attribute name="verticalHeaderHighlightSections">
    <bool>false</bool>
   </attribute>
   <attribute name="verticalHeaderMinimumSectionSize">
    <number>20</number>
   </attribute>
   <row>
    <property name="text">
     <string/>
    </property>
   </row>
   <column>
    <property name="text">
     <string/>
    </property>
   </column>
   <item row="0" column="0">
    <property name="text">
     <string/>
    </property>
   </item>
  </widget>
 </widget>
 <customwidgets>
  <customwidget>
   <class>MyTableView</class>
   <extends>QTableView</extends>
   <header>mytableview.h</header>
  </customwidget>
 </customwidgets>
 <tabstops>
  <tabstop>tableView</tabstop>
 </tabstops>
 <resources/>
 <connections/>
</ui>$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	1,	$$Text$$,	$$Bill No$$,	11.36,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	2,	$$Text$$,	$$Customer$$,	22.30,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	3,	$$NumericTS$$,	$$Amount$$,	20.22,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	4,	$$NumericTS$$,	$$S.Chrg %$$,	10.66,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	5,	$$NumericTS$$,	$$S.Chrg$$,	9.97,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	6,	$$Text$$,	$$Card#$$,	14.68,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	694,	7,	$$Text$$,	$$User$$,	11.08,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (695, $$Till Session Management$$, null, $$SELECT session_id, counter_code, session_no, start_date, end_date, total_sales, total_bills, float_amount, cash_total, closing_amount, (closing_amount - cash_total) AS short, print_count,
            CASE WHEN status = true THEN 'Active Session' else 'Closed Session' END
	FROM (
		SELECT PS.session_id, PS.counter_code, PS.session_no, PS.start_date, PS.end_date, PS.print_count, PS.float_amount, PS.closing_amount, PS.status,
	   		   SAL.total_sales, SAL.total_bills,
	  		   (coalesce(PS.float_amount,0) + (coalesce(TENDER.totalcash_tender,0) - coalesce(SAL.refund_amt,0)) -  coalesce(SR.return_cash,0) - coalesce(PAY.pay_amount,0) + coalesce(PAY.rec_amount,0)) AS cash_total
			FROM public.pos_sessions PS
	 			LEFT JOIN LATERAL (
		 			SELECT SUM(bill_amt) AS total_sales, SUM(refund_amt) AS refund_amt, COUNT(*) AS total_bills
 						FROM public.sales
						WHERE status = true AND session_id = PS.session_id
	 			) SAL ON true
	 			LEFT JOIN LATERAL (
					SELECT SUM(sr_amount) AS sr_amount, SUM(CASE WHEN adjustment_type = 'Return Cash' THEN sr_amount ELSE 0 END) AS return_cash
			 			FROM public.sales_return
	         			WHERE status = true AND session_id = PS.session_id
				) SR ON true
				LEFT JOIN LATERAL (
					SELECT sum(case when tran_type = 'Payments' then amount else 0 end) AS pay_amount,
		 	   				sum(case when tran_type = 'Receipts' then amount else 0 end) AS rec_amount
						FROM public.pos_payment_detail
						WHERE status = true AND session_id = PS.session_id
				)PAY ON true
				LEFT JOIN LATERAL (
					SELECT SUM(tender_amount) AS totalcash_tender
						FROM public.acc_tender_detail
						WHERE session_id = PS.session_id AND voucher_code = 5 AND tender_type = 1 AND status = true
				)TENDER ON true
		WHERE
			CASE WHEN istatus = true THEN PS.status = true
	 		ELSE PS.status = false AND PS.session_date::date BETWEEN 'ifrom_date' AND 'ito_date' END
		ORDER BY PS.session_date
		)PS;$$, $$QtRPT$$, null, -1, $$Dont Sort$$, true, null);
		
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	1,	$$Text$$,	$$Till$$,	6.957,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	2,	$$Text$$,	$$Session#$$,	6.040,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	3,	$$DateTime$$,	$$Start$$,	11.009,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	4,	$$DateTime$$,	$$End$$,	11.391,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	5,	$$NumericTS$$,	$$Sales$$,	8.945,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	6,	$$Text$$,	$$Bills$$,	4.817,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	7,	$$NumericTS$$,	$$Opening Cash$$,	7.798,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	8,	$$NumericTS$$,	$$Actual Cash (Sal-Refund-Pay)$$,	10.627,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	9,	$$NumericTS$$,	$$Closing Cash$$,	8.104,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	10,	$$NumericTS$$,	$$Cash Diff (+/-)$$,	7.339,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	11,	$$Text$$,	$$Prints$$,	5.428,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	695,	12,	$$Text$$,	$$Status$$,	11.697,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
		
			
UPDATE public.grid_details SET grid_sql = $$SELECT 
	TMP.emp_id,TMP.emp_name, DEPT.group_name, DESIG.designation_name,
	TMP.SERIAL_DATE::date, TMP.punches, TMP.status, TMP.remarks,
	to_char(TMP.working_hours, 'HH24:MI') AS working_hrs,
	CASE WHEN TMP.worked_hours != '00:00:00' THEN to_char(TMP.worked_hours, 'HH24:MI') END AS worked_hrs,
	CASE WHEN  TMP.ot_hours::integer != 0 THEN to_char(TMP.ot_hours * interval '1 minute', 'HH24:MI') END AS ot_hrs
FROM 
	attendance.mytable TMP
	INNER JOIN public.employee_master EMP ON EMP.emp_id = TMP.emp_id
	INNER JOIN public.acc_groups DEPT ON DEPT.group_id = EMP.department_id
	LEFT JOIN public.employee_designations DESIG ON DESIG.designation_id = EMP.designation_id
ORDER BY
	TMP.emp_id, TMP.serial_date;$$
WHERE grid_id = 645;

UPDATE public.grid_details SET grid_sql = $$SELECT PPD.payment_seq, PPD.amount, PPD.payment_to, EXPL.ledger_ename, PPD.narration
	FROM public.pos_payment_detail PPD
		 INNER JOIN public.acc_ledgers EXPL ON EXPL.ledger_code = PPD.payment_ledger
	WHERE PPD.terminal_code='iterminal_code' AND PPD.tran_type='itran_type' AND PPD.session_id = isession_id AND PPD.status = true
	ORDER BY PPD.payment_date;$$
WHERE grid_id = 690;

DELETE FROM public.grid_columns WHERE grid_id = 645;

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	0,	$$Text$$,	$$Employee_ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	1,	$$Text$$,	$$Employee$$,	14.832,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	2,	$$Text$$,	$$Department$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	3,	$$Text$$,	$$Designation$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	4,	$$Date$$,	$$Date$$,	8.104,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	5,	$$Text$$,	$$Punches$$,	25.076,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	6,	$$Text$$,	$$Status$$,	8.563,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	7,	$$Text$$,	$$Remarks$$,	22.248,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	8,	$$Text$$,	$$Working Hrs$$,	7.492,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	9,	$$Text$$,	$$Worked Hrs$$,	7.416,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	645,	10,	$$Text$$,	$$OT$$,	6.422,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
	    

-- FUNCTION: public.fsales(integer, bigint, character, integer, timestamp without time zone, integer, integer, text, text, text, character varying, character varying, bigint, bigint, date, integer, integer, character varying, date, character varying, character varying, character varying, integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, integer, boolean, boolean, boolean, boolean, boolean, boolean, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, character varying, numeric, numeric, integer, boolean, integer, character varying, boolean, character varying, character varying, character varying, character varying, boolean, character varying, numeric, bigint, numeric, numeric, numeric, numeric, numeric, character varying, character varying, character varying, character varying, character varying, character varying)
 DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	isale_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	isale_no integer DEFAULT NULL::integer,
	isale_cust_id integer DEFAULT NULL::integer,
	icust_name text DEFAULT NULL::text,
	icust_address text DEFAULT NULL::text,
	icust_place text DEFAULT NULL::text,
	icust_phone character varying DEFAULT NULL::character varying,
	icust_gstno character varying DEFAULT NULL::character varying,
	iso_id bigint DEFAULT NULL::bigint,
	iso_no bigint DEFAULT NULL::bigint,
	iso_date date DEFAULT NULL::date,
	isale_category integer DEFAULT NULL::integer,
	iprice_level integer DEFAULT NULL::integer,
	iuser_refno character varying DEFAULT NULL::character varying,
	iuser_date date DEFAULT NULL::date,
	ibill_refno character varying DEFAULT NULL::character varying,
	iorder_type character varying DEFAULT NULL::character varying,
	isale_type character varying DEFAULT NULL::character varying,
	idue_days integer DEFAULT NULL::integer,
	isalesman_id character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	idriver_id character varying DEFAULT NULL::character varying,
	isupervisor_id character varying DEFAULT NULL::character varying,
	ibroker_id character varying DEFAULT NULL::character varying,
	ivehicle_id character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	ivehicle_tripno integer DEFAULT NULL::integer,
	ienable_loading boolean DEFAULT NULL::boolean,
	ienable_unloading boolean DEFAULT NULL::boolean,
	ienable_freight boolean DEFAULT NULL::boolean,
	ienable_loyalty boolean DEFAULT NULL::boolean,
	ienable_promotion boolean DEFAULT NULL::boolean,
	ienable_commision boolean DEFAULT NULL::boolean,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	iitem_sch_disc numeric DEFAULT NULL::numeric,
	ibill_sch_disc numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_cooly numeric DEFAULT NULL::numeric,
	iitem_freight numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	ifree_disc_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ibill_amt numeric DEFAULT NULL::numeric,
	icredit_amount numeric DEFAULT NULL::numeric,
	isale_profit numeric DEFAULT NULL::numeric,
	idisc_brands character varying DEFAULT NULL::character varying,
	icash_amount numeric DEFAULT NULL::numeric,
	ibank_amount numeric DEFAULT NULL::numeric,
	ibank_account integer DEFAULT NULL::integer,
	ibill_del boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	ivoucherxml character varying DEFAULT NULL::character varying,
	isalesxml character varying DEFAULT NULL::character varying,
	itenderxml character varying DEFAULT NULL::character varying,
	irrnxml character varying DEFAULT NULL::character varying,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	iremarks character varying DEFAULT NULL::character varying,
	isurcharge_amt numeric DEFAULT NULL::numeric,
	isession_id bigint DEFAULT NULL::bigint,
	itender_amt numeric DEFAULT NULL::numeric,
	irefund_amt numeric DEFAULT NULL::numeric,
	itcs_perc numeric DEFAULT NULL::numeric,
	itcs_amt numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ipacked_by character varying DEFAULT NULL::character varying,
	iedit_remarks character varying DEFAULT NULL::character varying,
	iewb_detail character varying DEFAULT NULL::character varying,
	idoc_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml              XML;
DECLARE tenderxml         XML;
DECLARE voucherXML        XML;
DECLARE batchxml          XML;
DECLARE billnotype        CHARACTER VARYING;
DECLARE prefix            CHARACTER VARYING;
DECLARE voucherslno       BIGINT;
DECLARE chitno            INTEGER;
DECLARE idispatch_id      INTEGER;

DECLARE deltaken          BOOLEAN;
DECLARE otherstate        BOOLEAN;
DECLARE closeorder        BOOLEAN;
DECLARE mastercost        BOOLEAN;

DECLARE printcount        CHARACTER VARYING;
DECLARE saleid            BIGINT;
DECLARE tempstring        CHARACTER VARYING;

DECLARE stkarray          BIGINT[];
DECLARE avail_stock       NUMERIC DEFAULT 0;
DECLARE saleqty           NUMERIC DEFAULT 0;
DECLARE balanceqty        NUMERIC DEFAULT 0;
DECLARE temprow           RECORD;
DECLARE tempitemrow       RECORD;

DECLARE loyaltypv         NUMERIC DEFAULT 0;
DECLARE loyaltyamt        NUMERIC DEFAULT 0;
DECLARE loyarray          NUMERIC[];
DECLARE tmparray          NUMERIC[];

DECLARE auditjson JSON;

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 32);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'Mon-dd'), '/') END),
					invoice_no_type INTO prefix, billnotype
				FROM sales_categories
				WHERE category_id = isale_category;
			
			SELECT COALESCE(max(sale_no),0)+1 INTO isale_no
				FROM sales
				WHERE acc_year = iacc_year AND company_id = icompany_id AND sale_category = isale_category AND
					  CASE WHEN billnotype = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN billnotype = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN billnotype = 'User Wise' THEN user_id = iuser_id ELSE sale_no > 0 END;

			ibill_refno = CONCAT(prefix, isale_no::text);
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id)
				VALUES (isale_date, iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
						ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, true, iuser_id,
						icounter, isession_id) RETURNING trans_id INTO ivoucher_no;
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO auditjson;
			
			SELECT session_id, del_chit_no, del_taken, array_to_string(print_count, ','),
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, dispatch_id
				INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, idispatch_id
				FROM sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			IF (tempstring = 'Mobile Order')
			THEN
				UPDATE web_order_detail
					SET completed = false
					FROM sale_details
					WHERE sale_details.acc_year = iacc_year AND web_order_detail.detail_id = sale_details.order_det_id AND
					      sale_details.status = true AND sale_details.voucher_no = ivoucher_no;						  
			ELSIF (tempstring = 'Sales Order')
			THEN
				UPDATE sales_order_details
					SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
						so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
					FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
					WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
					UPDATE sales_orders
						SET billed_date  = null,
							so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
							del_items_count = (sales_orders.items_count - SOD.items_count)
						FROM
							sales SAL
							INNER JOIN LATERAL(
								SELECT COUNT(*) AS items_count
									FROM sales_order_details
									WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = SAL.so_id
							) SOD ON true
						WHERE
							SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = SAL.so_id;
			/*ELSIF (tempstring = 'Quotation')
			THEN
				UPDATE quotations SET quote_completed = false WHERE acc_year = iacc_year AND voucher_no = SAL.so_id;
				*/
			END IF;

			UPDATE stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;						
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
					  
			UPDATE public.loyaltysch_tran_hdr
				SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
					ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = isale_date, bill_date = isale_date, bill_amount = ibill_amt,
					ledger_code = isale_cust_id, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		IF (icredit_amount > 0)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date::date, ibill_refno, '', 'R', 0, 'Cr',
						ivoucher_no, isale_cust_id, isale_date::date, ibill_refno, isale_date::date + (interval '1 day' * idue_days),
				 		ibill_amt, icredit_amount, true, ibill_refno, isession_id, iuser_id, iremarks);
		END IF;
		
		--tender list
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv FROM public.loyaltysch_list WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0,
							-((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
							-(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2),
							0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						ls_points = ls_points - (((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2)
					WHERE ls_id = 1 AND ls_cust_id = isale_cust_id;
					
				loyaltypv := 0;
						
			ELSIF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 5)	--sales return redemption
			THEN
				FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, 5, isale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 	0, true, iremarks, true, iuser_id, isession_id, ibill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, icompany_id, ivoucher_no, isale_date, ibill_refno, isale_cust_id,
					   ((xpath('//tender_type/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						iuser_id, true, isession_id, icounter,
					   (xpath('//card_bank/text()', ixml))[1], (xpath('//card_no/text()', ixml))[1],
					   ((xpath('//card_expiry/text()', ixml))[1]::text)::date, (xpath('//card_payrefno/text()', ixml))[1]);
		END LOOP;
		
		ixml = XMLPARSE(CONTENT iewb_detail);
		
		INSERT INTO public.sales(
			voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			user_id, counter, remarks, surcharge_amt, session_id, tender_amt, refund_amt, tcs_perc, tcs_amt,
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type, cust_address)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date, isale_no, isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_freight, ienable_loyalty, ienable_promotion,
			 		ienable_commision, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
			 		ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
			 		icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ibill_amt, isale_profit,
			 		string_to_array(idisc_brands,',')::int[], icash_amount, ibank_amount, icredit_amount,
					ibank_account, CASE WHEN printcount is null THEN string_to_array('0,0,0', ',')::int[] ELSE string_to_array(printcount, ',')::int[] END,
			 		CASE WHEN chitno is null THEN 0 ELSE chitno END, deltaken, false, false, true, iuser_id,
			 		icounter, iremarks, isurcharge_amt, isession_id, itender_amt, irefund_amt, itcs_perc,
					itcs_amt, itotal_weight, idispatch_id, igst_type, istate_code,
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address) RETURNING sale_id INTO saleid;
					
		INSERT INTO public.sales_tranlog(
			voucher_no, acc_year, company_id, sale_id, sale_date, bill_refno, gross_value, cgst_value, sgst_value,
			igst_value, cess_value, tcs_value, other_charge, discount, round_off, bill_value,
			bill_remarks, cust_id, cust_name, cust_addr1, cust_addr2, cust_addr3, cust_loc, cust_pin, cust_stcd,
			cust_gsttype, cust_gstin, cust_ecom_gstin, reverse_charge, igston_intra, supply_type, subsupply_type,
			doc_type, ewb_vehno, ewb_transmode, ewb_transid, ewb_transnam,
			ewb_distance, ewb_docno, ewb_docdate, ewb_vehtype, ewb_tratype, ship_trdnm, ship_addr1, ship_addr2,
			ship_addr3, ship_loc, ship_pin, ship_stcd, ship_gstin, dispatch_trdnm, dispatch_addr1, dispatch_addr2,
			dispatch_addr3, dispatch_loc, dispatch_pin, dispatch_stcd, status, user_id, voucher_type,
			ship_stnam, dispatch_stnam, cust_stnam)
			VALUES (ivoucher_no, iacc_year, icompany_id, saleid, isale_date, ibill_refno, igross_amt,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN otherstate = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END, icess_amt, itcs_amt,
					(iother_charge+iitem_cooly+iitem_freight), icash_disc_amt, iround_off, ibill_amt,
					iremarks, isale_cust_id, (xpath('//cust_name/text()', ixml))[1]::text,
					(xpath('//cust_addr1/text()', ixml))[1]::text, (xpath('//cust_addr2/text()', ixml))[1]::text,
					(xpath('//cust_addr3/text()', ixml))[1]::text, (xpath('//cust_loc/text()', ixml))[1]::text,
					((xpath('//cust_pin/text()', ixml))[1]::text)::integer, (xpath('//cust_stdcd/text()', ixml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', ixml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', ixml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', ixml))[1]::text, ((xpath('//subsupply_type/text()', ixml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', ixml))[1]::text,
					((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer, (xpath('//ewb_transid/text()', ixml))[1]::text,
					(xpath('//ewb_transnam/text()', ixml))[1]::text, ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', ixml))[1]::text, ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', ixml))[1]::text, ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', ixml))[1]::text, (xpath('//ship_addr1/text()', ixml))[1]::text,
					(xpath('//ship_addr2/text()', ixml))[1]::text, (xpath('//ship_addr3/text()', ixml))[1]::text,
					(xpath('//ship_loc/text()', ixml))[1]::text, ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', ixml))[1]::text, (xpath('//ship_gstin/text()', ixml))[1]::text,
					(xpath('//dispatch_trdnm/text()', ixml))[1]::text, (xpath('//dispatch_addr1/text()', ixml))[1]::text,
					(xpath('//dispatch_addr2/text()', ixml))[1]::text, (xpath('//dispatch_addr3/text()', ixml))[1]::text,
					(xpath('//dispatch_loc/text()', ixml))[1]::text, ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', ixml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', ixml))[1]::text, (xpath('//dispatch_stnam/text()', ixml))[1]::text,
				    (xpath('//cust_stnam/text()', ixml))[1]::text);
					
		IF (auditjson is not null) THEN
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, ioriginal_record=>auditjson, iuser_id=>iuser_id, ilog_remarks=>iedit_remarks);
		END IF;
			 
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date, ibill_refno, isale_date,
					   ibill_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT isalesxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
							      godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
						  			   WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', batchxml))[1]::text
						  		  ELSE unit_id > 0 END) STOCK;
						
				IF ((xpath('//negative_stock/text()', ixml))[1]::text = 'false' AND saleqty > avail_stock)
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								(xpath('//item_eancode/text()', ixml))[1],
								((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//selling_wot/text()', ixml))[1]::text)::numeric)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = saleqty;
						saleqty = 0;
					ELSE
						balanceqty = temprow.stock;
						saleqty = saleqty - temprow.stock;
					END IF;
						
					INSERT INTO public.sale_details
						(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no,
					 	serial_no, expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id,
					 	item_weight, order_qty, item_qty, qty_length, free_tag, item_rate, rate_btax,
					 	item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
					 	bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt,
					 	inclusive_tax, item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt,
					 	igst_perc, igst_amt, cess_perc, cess_unit, cess_amt, item_freight,
					 	item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price,
					 	min_price, selling_price, sold_price, item_profit, ps_id, ps_remarks, is_free,
					 	salesman_id, remarks, status, price_level, service_item, selling_wot)
						VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, temprow.stock_id, temprow.batch_date,
					 			temprow.batch_no, temprow.serial_no, temprow.expiry_date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
					 			((xpath('//item_weight/text()', ixml))[1]::text)::numeric, ((xpath('//order_qty/text()', ixml))[1]::text)::numeric,
					 			balanceqty, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
					 			(xpath('//free_tag/text()', ixml))[1], ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					 			((xpath('//rate_btax/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
					 			((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric,
					 			((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
					 			iinclusive_tax, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,
	 				 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					 			CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
						 		CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						 		((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
						 		((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight/text()', ixml))[1]::text)::numeric,
								((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly/text()', ixml))[1]::text)::numeric,
								((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.cost_price WHEN (mastercost = false) THEN temprow.cost_price ELSE ((xpath('//cost_price/text()', ixml))[1]::text)::numeric END,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//min_price/text()', ixml))[1]::text)::numeric, ((xpath('//selling_price/text()', ixml))[1]::text)::numeric,
								((xpath('//sold_price/text()', ixml))[1]::text)::numeric, ((xpath('//item_profit/text()', ixml))[1]::text)::numeric,
								((xpath('//ps_id/text()', ixml))[1]::text)::integer, (xpath('//ps_remarks/text()', ixml))[1],
								(xpath('//is_free/text()', ixml))[1], ((xpath('//salesman_id/text()', ixml))[1]::text)::integer,
								(xpath('//remarks/text()', ixml))[1], true, ((xpath('//price_level/text()', ixml))[1]::text)::integer,
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year AND stock_id = temprow.stock_id AND ((xpath('//service_item/text()', ixml))[1])::text = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
		
		/*UPDATE stocks
			SET stock = (stock - SAL.item_qty)
			FROM (SELECT stock_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;*/
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
			(SELECT
				ivoucher_no, iacc_year, isale_date, isale_date, icompany_id, 5, ibill_refno, ibill_refno,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -SD.item_qty, STK.cost_price, SD.sold_price,
			 	STK.pur_price_wot, STK.batch_no
			 	FROM
			 		public.sale_details SD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
			 		INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SD.stock_id
			 	WHERE
					SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.service_item = 'N');
				
		--sales order
		IF (iorder_type = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty + BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty + BOD.item_qty) >= sales_order_details.item_qty THEN true ELSE false END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;						
				
			UPDATE sales_orders
				SET billed_date = isale_date,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM ( SELECT COUNT(*) AS items_count
							FROM sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iso_id
					) SOD
				WHERE
					sales_orders.acc_year = iacc_year AND sales_orders.so_id = iso_id;
		ELSIF (iorder_type = 'Mobile Order')
		THEN
			UPDATE web_order_detail
				SET completed = true
				FROM sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no
					  AND web_order_detail.detail_id = sale_details.order_det_id;
					  
			UPDATE web_orders
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN true ELSE false END FROM web_order_detail WHERE completed = true AND order_id = web_orders.order_id) END
				WHERE order_id = iso_id;
		ELSIF (iorder_type = 'Quotation')
		THEN
			UPDATE quotations SET quote_completed = true WHERE acc_year = iacc_year AND voucher_no = iso_id;
		END IF;

		--loyalty
		IF (ienable_loyalty = true)
		THEN
			FOR temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM
						public.loyaltysch_list SCHEME
						INNER JOIN customers CUST ON CUST.cust_id = isale_cust_id
					WHERE
						((CASE WHEN SCHEME.ls_cust_type = 'Selected Areas' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.area_id] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Types' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.cust_type] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Customers' THEN SCHEME.ls_cust_codes @> ARRAY[isale_cust_id] END)
						 OR (SCHEME.ls_cust_type = 'All Customers'))
						 AND isale_date::date BETWEEN SCHEME.ls_start_date::date AND SCHEME.ls_end_date::date
						 AND SCHEME.ls_bill_type IN ('All', isale_type)
						 AND SCHEME.ls_comp_id IN (0, icompany_id) AND SCHEME.ls_active = true
						 AND SCHEME.status = true
    		LOOP
				loyaltypv = 0;
				loyaltyamt = 0;
				loyarray = array[array[0,0,0,0], array[0,0,0,0]];
				
				IF (temprow.ls_type = 'Item Master PV')
				THEN
					SELECT SUM(ITEM.loyalty_pv * SD.item_qty)::decimal(15,2), SUM(SD.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
						FROM public.sale_details SD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
											
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(SD.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM public.sale_details SD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
				
					SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
						FROM public.loyaltysch_points
						WHERE lspt_exceeds <= loyaltyamt AND lspt_ls_id = temprow.ls_id
						ORDER BY lspt_slno DESC LIMIT 1;
					
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
						
				ELSIF (temprow.ls_type = 'Invoice Item Amount')
				THEN
					FOR tempitemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = temprow.ls_id
					LOOP
						SELECT SUM(SD.net_amount)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_details SD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								  CASE
									WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = temprow.ls_id AND lspt_item_id = tempitemrow.lspt_item_id AND
								  lspt_unit_id = tempitemrow.lspt_unit_id AND lspt_exceeds <= loyaltyamt
							ORDER BY lspt_slno DESC LIMIT 1;

						loyarray := loyarray || array[tempitemrow.lspt_item_id, tempitemrow.lspt_unit_id, loyaltyamt, loyaltypv];
					END LOOP;						
					
				ELSIF (temprow.ls_type = 'Invoice Item Qty')
				THEN
					FOR tempitemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = temprow.ls_id
					LOOP
						SELECT SUM(SD.item_qty)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_details SD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								  CASE
								  	WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
						    		WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
								 	WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
								  END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = temprow.ls_id AND lspt_item_id = tempitemrow.lspt_item_id AND
								  lspt_unit_id = tempitemrow.lspt_unit_id AND lspt_exceeds <= loyaltyamt
							ORDER BY lspt_slno DESC LIMIT 1;
												
						loyarray := loyarray || array[tempitemrow.lspt_item_id, tempitemrow.lspt_unit_id, loyaltyamt, loyaltypv];
						
					END LOOP;
				END IF;
				   
				loyaltyamt := 0;
				loyaltypv := 0;
				FOREACH tmparray SLICE 1 IN ARRAY loyarray
   				LOOP					
 					IF (tmparray[4] > 0)
 					THEN
						INSERT INTO public.loyaltysch_tran_dtl(
							ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
							ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
							VALUES (temprow.ls_id, isale_cust_id, 5, isale_date, ivoucher_no, ibill_refno,
									tmparray[1], tmparray[2], tmparray[3], tmparray[4], 0, NOW(), true);
						loyaltyamt := loyaltyamt + tmparray[3];
						loyaltypv := loyaltypv + tmparray[4];
 					END IF;
   				END LOOP;
				
				IF (loyaltypv > 0)
				THEN
					IF NOT EXISTS (SELECT 1 FROM public.loyaltysch_tran_hdr WHERE ls_id = temprow.ls_id AND ls_cust_id = isale_cust_id)
					THEN					
						INSERT INTO public.loyaltysch_tran_hdr(
							ls_id, ls_cust_id, ls_amount, ls_points, ls_start_date, ls_end_date, ls_redeem_date, ls_redeem_no, ls_redeem_points, ts_status, ts_date)
							VALUES (temprow.ls_id, isale_cust_id, loyaltyamt::DECIMAL(15,2), loyaltypv::DECIMAL(15,2), NOW(), NOW(), NOW(), 0, 0, true, NOW());
					ELSE
						UPDATE public.loyaltysch_tran_hdr
							SET ls_amount = ls_amount + loyaltyamt::DECIMAL(15,2),
								ls_points = ls_points + loyaltypv::DECIMAL(15,2)
							WHERE ls_id = temprow.ls_id AND ls_cust_id = isale_cust_id;
					END IF;					
				END IF;
				
			END LOOP;
		END IF;
		
	--perform salesman commission
	IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 40 AND conf_value = 'Yes')
	THEN
		PERFORM fsalesman_commision(2, iacc_year, 'Sales', ivoucher_no);
	END IF;
		
	--eInvoice generation
	SELECT CASE WHEN (igst_type = 'Regular' AND idoc_type = 'Tax Invoice' AND
					  COMP.einvoice_applicable = true AND isale_date::date >= COMP.einvoice_date AND
				   	  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
				THEN true ELSE false END AS einvoice_applicable,
			CASE WHEN (COMP.eway_applicable = true AND isale_date::date >= COMP.eway_date AND
					  ((COMP.state_code != istate_code AND ibill_amt > COMP.eway_inter_limit)
			 			OR (COMP.state_code = istate_code AND COMP.eway_intra_apl = true AND ibill_amt > COMP.eway_intra_limit)) AND
					  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
				THEN true ELSE false END, sms_applicable, data_exp_apl
			INTO ienable_loyalty, ienable_freight, ienable_promotion, iregional
	FROM public.companys COMP WHERE COMP.comp_id = icompany_id;
	
	--sms sending
	SELECT CASE WHEN (auto_sms AND active_status AND ienable_promotion) THEN true ELSE false END INTO ienable_promotion
		FROM sms_settings WHERE sms_id = 2;
	
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, ibill_refno AS bill_refno, iso_id AS so_no, iregional AS data_exp_apl,
		   ienable_loyalty AS einvoice, ienable_freight AS eway_bill, ienable_promotion AS auto_sms;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2)	--select sales
	THEN
		OPEN icursor FOR
		SELECT
			SAL.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(category_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(category_name), ','), ',') END FROM item_categories WHERE category_id = ANY(SAL.disc_brands)) AS discbrand_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.loadman_id) ) AS loadman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.packed_by) ) AS packed_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.driver_id)) AS driver_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name
			FROM
				public.sales SAL
			WHERE
				SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select sale detail
	THEN
		OPEN icursor FOR
		SELECT
			SD.item_slno, SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id,
			SD.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN true ELSE ITEM.allow_negative_stock END AS allow_negative_stock,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
			AVG(SD.cost_price) AS cost_price, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id				
				INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
			GROUP BY
				SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id, SD.godown_id,
				GDN.godown_name, SD.item_weight, SD.order_qty, SD.qty_length, SD.free_tag, SD.item_rate,
				SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty, SD.item_discount, SD.sch_disc_perc,
				SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc, SD.bill_schm_amt, SD.cash_disc_perc,
				SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax, SD.item_tax_perc, SD.item_tax_amt,
				SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight, SD.item_freight_amt, SD.item_cooly,
				SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price, SD.selling_price, SD.sold_price, 
				SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free, SD.salesman_id, SD.remarks, SD.service_item,
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname,
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level
			ORDER BY
				SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select batch detail
	THEN
		OPEN icursor FOR
		SELECT
			SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date, GDN.godown_name, SD.godown_id,
			SD.unit_id, UNIT.unit_desc, SUM(SD.item_qty) AS item_qty, SD.item_slno,
			'' AS stock_id, SUM(SD.curr_stock+SD.item_qty) AS stock
		FROM
			sale_details SD
			INNER JOIN godowns GDN ON GDN.godown_id = SD.godown_id
			INNER JOIN units UNIT ON UNIT.unit_id = SD.unit_id
		WHERE
			SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
		GROUP BY
			GDN.godown_name, SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date,
			SD.godown_id, SD.unit_id, UNIT.unit_desc, SD.item_slno
		ORDER BY
			SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year=iacc_year AND voucher_no=ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type INTO tempstring FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (tempstring = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
			UPDATE sales_orders
				SET billed_date  = null,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM
					sales SAL
					INNER JOIN LATERAL(
						SELECT COUNT(*) AS items_count
							FROM sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = SAL.so_id
					) SOD ON true
				WHERE
					SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = SAL.so_id;
		ELSIF (tempstring = 'Quotation')
		THEN
			UPDATE public.quotations
				SET quote_completed = false
				FROM public.sales SAL
				WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND
					  quotations.acc_year = iacc_year AND quotations.voucher_no = SAL.so_id;
		END IF;
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
		
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code,
			deleted_date, deleted_remarks, created_user, deleted_user, deleted_counter)
			(SELECT acc_year, voucher_no, 5, sale_date, bill_refno, bill_amt, sale_cust_id, current_date,
			 	iremarks, user_id, iuser_id, icounter
				FROM sales
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE sale_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE sales_tranlog SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE sales SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING bill_refno INTO ibill_refno;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);		

		OPEN icursor FOR
		SELECT data_exp_apl FROM public.companys WHERE comp_id = icompany_id;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 6)	--hold sales
	THEN
		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING sale_date INTO isale_date;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		ibill_refno := (SELECT coalesce(max(sale_no)+1, 0) FROM sales WHERE sales_held = true);
		
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			VALUES (iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
					ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, false, iuser_id,
					icounter) RETURNING trans_id INTO ivoucher_no;
					
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date, isale_no, isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_freight, ienable_loyalty, ienable_promotion,
			 		ienable_commision, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
			 		ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
			 		icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ibill_amt, isale_profit,
			 		string_to_array(idisc_brands,',')::int[], icash_amount, ibank_amount, icredit_amount,
					ibank_account, string_to_array('0,0,0', ',')::int[], 0, false, true, false, false,
					iuser_id, icounter, iremarks, igst_type, istate_code) RETURNING sale_id INTO saleid;
					
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT isalesxml))
		LOOP
			 INSERT INTO public.sale_details
				(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no,
			 	serial_no, expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id,
			 	item_weight, order_qty, item_qty, qty_length, free_tag, item_rate, rate_btax,
			 	item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
			 	bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt,
			 	inclusive_tax, item_tax_perc, item_tax_amt, cess_perc, cess_unit, cess_amt, item_freight,
			 	item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price,
			 	min_price, selling_price, sold_price, item_profit, ps_id, ps_remarks, is_free,
			 	salesman_id, remarks, status, price_level, service_item)
				VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
			 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, null, null,
			 			null, null, null, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
			 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
			 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
			 			((xpath('//item_weight/text()', ixml))[1]::text)::numeric, ((xpath('//order_qty/text()', ixml))[1]::text)::numeric,
			 			((xpath('//itemqty/text()', ixml))[1]::text)::numeric, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
			 			(xpath('//free_tag/text()', ixml))[1], ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
			 			((xpath('//rate_btax/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
			 			((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric,
			 			((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
			 			iinclusive_tax, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,
				 		((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
				 		((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight/text()', ixml))[1]::text)::numeric,
						((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly/text()', ixml))[1]::text)::numeric,
						((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric, ((xpath('//max_price/text()', ixml))[1]::text)::numeric,
						((xpath('//min_price/text()', ixml))[1]::text)::numeric, ((xpath('//selling_price/text()', ixml))[1]::text)::numeric,
						((xpath('//sold_price/text()', ixml))[1]::text)::numeric, ((xpath('//item_profit/text()', ixml))[1]::text)::numeric,
						((xpath('//ps_id/text()', ixml))[1]::text)::integer, (xpath('//ps_remarks/text()', ixml))[1],
						(xpath('//is_free/text()', ixml))[1], ((xpath('//salesman_id/text()', ixml))[1]::text)::integer,
						(xpath('//remarks/text()', ixml))[1], false, ((xpath('//price_level/text()', ixml))[1]::text)::integer,
					   	(xpath('//service_item/text()', ixml))[1]);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 7)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin,
			CUST.gst_no, CUST.cust_id, CUST.area_id, CUST.cust_type, CUST.debit_days, CUST.freight_charge,
			CUST.debit_allowed, AREA.distance_km, CUST.cust_phone1, CUST.cooly, CUST.allow_promotion,
			CUST.allow_loyalty, CUST.price_level, CUST.allow_discount, CUST.overdue_billing, CUST.cust_disc_perc,
			CUST.default_salesman[1] AS salesman_id, EMP.salesman_name, CUST.debit_limit,
			COMP.tcs_applicable AS tcs_company, CUST.gst_type, CUST.state_code,
			CON.contract_id, SAL.total_sales, LOYCRD.cust_points, CUST.state_name,
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer,
			true AS cust_pan
			--CASE WHEN CUST.gst_type = 'UnRegistered' AND CUST.aadhar_no::text = '' THEN false ELSE true END AS cust_pan
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT ls_points AS cust_points
						FROM public.loyaltysch_tran_hdr
						WHERE ls_cust_id = isale_cust_id AND ls_id = 1
				) LOYCRD ON true
				LEFT JOIN LATERAL(
					SELECT contract_id FROM public.contracts WHERE customer_id = CUST.cust_id AND active_status = true AND status = true LIMIT 1
				) CON ON true
				LEFT JOIN LATERAL (
					SELECT emp_name AS salesman_name FROM public.employee_master WHERE emp_id = CUST.default_salesman[1]
				) EMP ON true
				LEFT JOIN LATERAL (
					SELECT SUM(bill_amt) AS total_sales
						FROM public.sales
						WHERE COMP.tcs_applicable = true AND acc_year = iacc_year AND company_id = icompany_id AND sale_cust_id = isale_cust_id AND status = true AND sale_date < isale_date--voucher_no != ivoucher_no
				) SAL ON true
			WHERE
				CUST.cust_id = isale_cust_id;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE icompany_id BETWEEN from_km AND to_km ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.weigh_scale, UNIT.decimal_count, ITEM.batch_config,			
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code AS barcode,
			(REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.service_item = true THEN true ELSE ITEM.allow_negative_stock END AS allow_negative_stock
		FROM
			public.item_master ITEM
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN isale_no > 0 THEN isale_no ELSE RATE.godown_id END)
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			LEFT JOIN LATERAL (
				SELECT SUM(stock) AS stock
					FROM public.stocks
					WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND company_id = icompany_id
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT ean_code FROM public.ean_codes WHERE item_id = isale_cust_id AND status = true LIMIT 1
			) EAN ON true
			LEFT JOIN LATERAL (
				SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(icust_name) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings,
			PS.ps_min_qty, PS.is_coupon, array_to_string(PS.ps_customers, ',') AS ps_customers,
			array_to_string(array_agg(PI.promotion_item order by PI.serial_id), ',') AS promotion_item, 
			array_to_string(array_agg(PI.promotion_uom order by PI.serial_id), ',') AS promotion_uom,
			array_to_string(array_AGG(PI.disc_qty order by PI.serial_id), ',') AS promotion_disc
			FROM
				promotion_schemes PS
				LEFT JOIN promotion_items PI ON PI.ps_id = PS.ps_id
			WHERE
				PS.ps_active = true
			GROUP BY
				PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_customers,
				PS.ps_item_settings, PS.ps_min_qty
			ORDER BY
				CASE PS.ps_type	WHEN 'Discount On Items' THEN 1
      							WHEN 'Free On Items' THEN 2
      							WHEN 'Discount On Bill Amount' THEN 3
      							WHEN 'Free On Bill Amount' THEN 4
      							ELSE 5 --needed only is no IN clause above. eg when = 'b'
   				END, ps_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 12)	--promotion offers
	THEN
		OPEN icursor FOR
		SELECT OFFER.*
			FROM promotion_offers OFFER
				 INNER JOIN promotion_schemes PS ON PS.ps_id = OFFER.ps_id
			WHERE PS.ps_active = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--mobile orders
	THEN
		OPEN icursor FOR
		SELECT
			WO.*, (SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM web_orders WO
			WHERE WO.order_id = ivoucher_no;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--mobile order detail
	THEN
		OPEN icursor FOR
		SELECT 
			WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			WOD.disc_amount, WOD.detail_id, WOD.promo_flag
			FROM
				web_order_detail WOD				
				INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE
				WOD.order_id = ivoucher_no AND ITEM.item_comp_id IN (0, icompany_id) AND WOD.status = true
			ORDER BY
				ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--sale orders
	THEN
		OPEN icursor FOR
		SELECT
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place
			FROM
				sales_orders SO
				INNER JOIN customers CUST ON CUST.cust_id = SO.so_cust_id
				LEFT JOIN LATERAL (
					SELECT COALESCE(SUM(other_charge), 0) AS other_charge
						FROM sales
						WHERE acc_year = iacc_year AND so_id = SO.so_id AND status = true
				) SAL ON true
			WHERE
				SO.acc_year = iacc_year AND SO.so_no = iso_no AND SO.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--sale order detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, (SOD.item_qty - SOD.item_del_qty) AS order_qty, ITEM.add_freight,
			ITEM.item_group_id, ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			(REORDER.min_level - STOCK.stock) AS reorder_qty
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				LEFT JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = SOD.item_id AND unit_id = SOD.unit_id AND godown_id = SOD.godown_id AND company_id = icompany_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year AND RSOD.so_id = iso_id AND RSOD.so_completed = false AND RSOD.so_canceled = false
						GROUP BY RSOD.item_id, RSOD.unit_id, RORD.min_level
				) REORDER ON REORDER.item_id = SOD.item_id AND REORDER.unit_id = SOD.unit_id
			WHERE
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false
			ORDER BY
				SOD.so_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--cancel so
	THEN
		UPDATE sales_order_details
			SET so_completed = true, so_canceled  = true
			WHERE acc_year = iacc_year AND so_det_id = icompany_id;
			
		UPDATE sales_orders		
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = (sales_orders.items_count - SOD.items_count)
			FROM ( SELECT COUNT(*) AS items_count
						FROM sales_order_details
						WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = ivoucher_no
				 ) SOD
			WHERE
				sales_orders.acc_year = iacc_year AND sales_orders.so_id = ivoucher_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 18)	--cancel mobile order
	THEN
		/*UPDATE web_order_detail
			SET canceled = true
			WHERE detail_id = icompany_id;
					  
		UPDATE android_imports 
			SET order_status = (SELECT CASE WHEN count(*) > 0 THEN 'Y' ELSE 'N' END FROM android_import_detail WHERE order_status = 'Y' AND serial_id = android_imports.serial_id)
			WHERE serial_id = iso_id;*/
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	----Existence of Payment
	THEN
		SELECT CASE WHEN (einv_irn is not null and einv_canceled = 0) THEN true ELSE false END AS einvoice,
			   CASE WHEN (ewb_no is not null and ewb_canceled = 0) THEN true ELSE false END AS eway_bill,
			   CASE WHEN einv_irn is not null THEN true ELSE false END AS edit_einv,
			   CASE WHEN ewb_no is not null THEN true ELSE false END AS edit_ewb
			   INTO ienable_loyalty, ienable_promotion, ienable_loading , ienable_unloading
			FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		SELECT acc_refno, -payable INTO iuser_refno, ibags_count
			FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		OPEN icursor FOR
		SELECT ienable_loyalty AS einvoice, ienable_promotion AS eway_bill, ienable_loading AS edit_einv, ienable_unloading AS edit_ewb,  iuser_refno AS acc_refno, ibags_count AS payable;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--quotation
	THEN
		OPEN icursor FOR
		SELECT * FROM quotations WHERE voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--quotation detail
	THEN
		OPEN icursor FOR
		SELECT QUOTED.* --, STK.total_stock
			FROM quote_details QUOTED
				 INNER JOIN item_master ITEM ON ITEM.item_id = QUOTED.item_id
				 /*LEFT JOIN LATERAL (
					 SELECT SUM(stock) AS total_stock
					 	FROM stocks
					 	WHERE ITEM.batch_config = 1 AND acc_year = iacc_year AND item_id = QUOTED.item_id AND unit_id = QUOTED.unit_id AND max_price = QUOTED.max_price
				 ) STK ON true*/
			WHERE QUOTED.voucher_no = ivoucher_no AND ITEM.item_comp_id IN (0, icompany_id)
			ORDER BY QUOTED.quote_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--check has return
	THEN
		OPEN icursor FOR
		SELECT true FROM sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 23)	--vehicle trip no
	THEN
		OPEN icursor FOR
		SELECT DISTINCT(vehicle_tripno) FROM sales WHERE acc_year = iacc_year AND sale_date::date = current_date AND vehicle_id[1] = ivehicle_id::int
		UNION ALL
		SELECT COALESCE(max(vehicle_tripno),0)+1  FROM sales WHERE acc_year = iacc_year AND sale_date::date = current_date AND vehicle_id[1] = ivehicle_id::int;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--delete hold bill
	THEN
		DELETE FROM sale_details WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM sales WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM acc_voucher_header WHERE acc_year=iacc_year AND trans_id=ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--tender types
	THEN
		OPEN icursor FOR
		SELECT TENDER.*, LEDGER.ledger_ename
			FROM tender_master TENDER
			     INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = TENDER.tender_ledger
			WHERE TENDER.active_status = true
			ORDER BY TENDER.display_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--select tender detail
	THEN
		OPEN icursor FOR
		SELECT TENDER.*, LEDGER.ledger_ename
			FROM acc_tender_detail TENDER
				 INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = TENDER.tender_ledger
			WHERE TENDER.acc_year = iacc_year AND TENDER.voucher_no = ivoucher_no
			ORDER BY TENDER.detail_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)	--select return redemption
	THEN
		OPEN icursor FOR
		SELECT
			INV.origin_voucher, INV.bill_refno, INV.bill_amount, INV.paid, INV.balance, INV.adjusted
			FROM (
				SELECT
					ACC.bill_refno, ACC.bill_amount, ACC.origin_voucher, -RCT.payable AS receipt, -RCT.volume_disc AS discount,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					-RCT.payable AS adjusted
					FROM
						acc_pendings ACC
						LEFT JOIN LATERAL (
							SELECT	origin_voucher, payable, volume_disc
								FROM acc_pendings
								WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND is_voucher_entry = true
						) RCT ON true
					WHERE
						ACC.acc_year = iacc_year AND ACC.ledger_code = isale_cust_id
						AND ACC.voucher_no != ivoucher_no AND ACC.company_id = icompany_id
					GROUP BY
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher, RCT.payable, RCT.volume_disc
				) AS INV
			WHERE
				INV.balance < 0
			ORDER BY
				INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)	--loyalty redemption
	THEN
		OPEN icursor FOR
		SELECT
			SAL.ls_points, GIFT.gift_points, SCHEME.ls_point_inr
			FROM public.loyaltysch_tran_hdr SAL
				 INNER JOIN public.loyaltysch_list SCHEME ON SCHEME.ls_id = SAL.ls_id
				 INNER JOIN public.loyaltysch_gift GIFT ON GIFT.gift_ls_id = SAL.ls_id
			WHERE SAL.ls_cust_id = isale_cust_id AND SAL.ls_id = 1
			ORDER BY GIFT.gift_slno
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29)	--sales verification (sales validation screen, sales main screen)
	THEN
		UPDATE sales SET sales_valid = ienable_loading WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 30)	--update delivery status (sales validation screen, pick list screen)
	THEN		
		UPDATE public.sales
			SET del_taken = true, bill_del = true, del_chit_no = -1,
				loadman_id = string_to_array(iloadman_id,',')::int[],
				driver_id = string_to_array(idriver_id,',')::int[],
			 	supervisor_id = string_to_array(isupervisor_id,',')::int[],
				vehicle_id = string_to_array(ivehicle_id,',')::int[],
				vehicle_no = ivehicle_no
			WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iuser_refno,',')::int[]);
		OPEN icursor FOR
		SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END AS godown_list FROM public.configs WHERE conf_id = 68;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 31)	--sales order to invoice
	THEN
		OPEN icursor FOR
		SELECT ORD.so_no, SO.item_comp_id AS item_comp_id
			FROM sales_orders ORD
			LEFT JOIN LATERAL (
				SELECT CASE WHEN ITEM.item_comp_id = 0 THEN 1 ELSE ITEM.item_comp_id END AS item_comp_id, SO.so_no
					FROM sales_orders SO
				 	INNER JOIN sales_order_details SOD ON SOD.acc_year = iacc_year AND SOD.so_id = SO.so_id
				 	INNER JOIN item_master ITEM ON ITEM.item_id = SOD.item_id
				WHERE SO.acc_year = iacc_year AND SO.so_no = ANY(string_to_array(iremarks, ',')::int[])
				GROUP BY ITEM.item_comp_id, SO.so_no
			) SO ON SO.so_no = ORD.so_no
		WHERE ORD.acc_year = iacc_year AND ORD.so_no = ANY(string_to_array(iremarks, ',')::int[])
		GROUP BY ORD.so_no, SO.item_comp_id
		ORDER BY sort_arrayidx(string_to_array(iremarks, ',')::bigint[], ORD.so_no), SO.item_comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 32)	--select customer using mobile no
	THEN
		OPEN icursor FOR
		SELECT cust_id FROM customers WHERE REPLACE(cust_phone1,' ','') = REPLACE(icust_phone,' ','') AND status = true AND active_status = true LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 33)	--counter receivable bills
	THEN
		UPDATE sales SET del_date = NOW(), bill_del = true WHERE voucher_no = ANY(string_to_array(ibill_refno,',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 34)	--tcs master
	THEN
		OPEN icursor FOR
		SELECT * FROM tcs_master WHERE tcs_id = 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 35)	--copy company
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND comp_id != icompany_id ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 36)	--qty based rate
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN iprice_level = 0 THEN sales_pricea WHEN iprice_level = 1 THEN sales_priceb ELSE sales_pricec END AS sales_price
			FROM item_qty_rates
			WHERE item_id = isale_no AND ibill_amt BETWEEN start_qty AND end_qty;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 37)	--select sales
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, CUST.cust_ename, CUST.cust_eadd2, SAL.bill_amt, USR.user_name,
			SAL.status, SAL.sale_type, SAL.bill_del, SAL.sale_cust_id, SAL.company_id, ACC.acc_refno, ACC.payable,
			ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',' ) AS salesman_name, SAL.sales_valid, CUST.debit_allowed
			FROM
				public.sales SAL
				INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				INNER JOIN public.users_list USR ON USR.user_id = SAL.user_id
				LEFT JOIN public.employee_master EMP ON EMP.emp_id = ANY(SAL.salesman_id)
				LEFT JOIN LATERAL (
					SELECT acc_refno, -payable AS payable
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND origin_voucher = SAL.voucher_no AND cr_dr = 'Dr' LIMIT 1
				) ACC ON true
			WHERE
				SAL.acc_year = iacc_year AND SAL.bill_refno = ANY(string_to_array(ibill_refno,','))
			GROUP BY
				SAL.voucher_no, SAL.bill_refno, SAL.sale_date, CUST.cust_ename, CUST.cust_eadd2, SAL.bill_amt,
				USR.user_name, SAL.status, SAL.sale_type, SAL.bill_del, SAL.sale_cust_id, SAL.company_id,
				ACC.acc_refno, ACC.payable, SAL.sales_valid, CUST.debit_allowed;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 38)	--bulk tender entry
	THEN
		FOREACH ixml in array xpath('//BillList', XMLPARSE(CONTENT isalesxml))
		LOOP
			SELECT * INTO temprow FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint;
			DELETE FROM public.acc_pendings WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;			
			DELETE FROM public.acc_vouchers WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
			DELETE FROM public.acc_vouchers WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no AND ledger_code IN (SELECT tender_ledger FROM public.acc_tender_detail WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no);
			DELETE FROM public.acc_tender_detail WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;
			DELETE FROM public.loyalty_sales WHERE voucher_no = temprow.voucher_no;
			
			UPDATE public.sales
				SET credit_amount = ((xpath('//credit_amount/text()', ixml))[1]::text)::numeric,
					surcharge_amt = ((xpath('//surcharge_amt/text()', ixml))[1]::text)::numeric,
					tender_amt = ((xpath('//tender_amt/text()', ixml))[1]::text)::numeric,
					refund_amt = 0
				WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;
			
			IF (((xpath('//credit_amount/text()', ixml))[1]::text)::numeric > 0)
			THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				 	VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5,
							temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
							temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date,
							temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
				 			temprow.bill_amt, ((xpath('//credit_amount/text()', ixml))[1]::text)::numeric,
					 		true, temprow.bill_refno, temprow.session_id, temprow.user_id, temprow.remarks);
			END IF;
			
			FOREACH tenderxml in array xpath('//TenderList', XMLPARSE(CONTENT ixml))
			LOOP
				IF (((xpath('//tender_type/text()', tenderxml))[1]::text)::integer = 6)	--loyalty redemption
				THEN
					INSERT INTO public.loyalty_sales(
						voucher_no, ls_id, customer_id, bill_pv, sale_date, crdr, remarks, status)
						(SELECT
							temprow.voucher_no, ls_id, temprow.sale_cust_id, -(((xpath('//tender_amount/text()', tenderxml))[1]::text)::numeric/amount_eachpv)::numeric(7,2),
							temprow.sale_date, 'Dr', 'Redeem from Sales', true
							FROM loyalty_schemes WHERE ls_id = 1);
				/*ELSIF (((xpath('//tender_type/text()', tenderxml))[1]::text)::integer = 5)	--sales return redemption
				THEN
					FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
					LOOP
						INSERT INTO public.acc_pendings(
							voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
							user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
							ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
							volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
						(SELECT
				 			temprow.voucher_no, acc_year, company_id, 5, temprow.sale_date, voucher_refno, user_refno, 'P', 0,
					 		'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 		due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 		0, true, iremarks, true, temprow.user_id, temprow.session_id, temprow.bill_refno
				 			FROM acc_pendings
				 			WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
					END LOOP;*/
				END IF;
			
				INSERT INTO public.acc_tender_detail(
					acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
					tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
					user_id, status, session_id, counter)
					VALUES (temprow.acc_year, 5, temprow.company_id, temprow.voucher_no, temprow.sale_date,
							temprow.bill_refno, temprow.sale_cust_id,
					   		((xpath('//tender_type/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_id/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_ledger/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_amount/text()', tenderxml))[1]::text)::numeric,
					   		((xpath('//surcharge_perc/text()', tenderxml))[1]::text)::numeric,
					   		((xpath('//surcharge_amount/text()', tenderxml))[1]::text)::numeric,
							temprow.user_id, true, temprow.session_id, temprow.counter);
			END LOOP;
			
			FOREACH voucherXML in array xpath('//VoucherList', XMLPARSE(CONTENT ixml)) 
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES(temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date,
						   temprow.bill_refno, temprow.sale_date, temprow.bill_refno, null,
						   (xpath('//voucher_crdr/text()', voucherXML))[1],
						   ((xpath('//ledger_code/text()', voucherXML))[1]::text)::integer,
					   	   ((xpath('//opp_ledger_code/text()', voucherXML))[1]::text)::integer,
					   	   ((xpath('//amount/text()', voucherXML))[1]::text)::numeric, 'Y',
					   	   (xpath('//remarks/text()', voucherXML))[1], true, temprow.session_id);
			END LOOP;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 39)	--select compliment gift
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN SAL.sale_date is null THEN GIFT.comsch_item_id ELSE 0 END AS comsch_item_id, GIFT.comsch_name, SAL.sale_date, SAL.bill_refno
			FROM public.compsch_list GIFT
				 LEFT JOIN LATERAL (
					 SELECT SAL.sale_date, SAL.bill_refno
					 	FROM public.sales SAL
					 	     INNER JOIN public.sale_details SD ON SD.voucher_no = SAL.voucher_no
					 	WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND
					 		  SAL.sale_cust_id = isale_cust_id AND SAL.status = true AND SD.item_id = GIFT.comsch_item_id
				 ) SAL ON true
			WHERE iso_date BETWEEN GIFT.comsch_begin_date AND GIFT.comsch_end_date AND GIFT.comsch_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 40)	--select item with search code
	THEN
		IF (length(iacc_year) <= 1)
		THEN
			OPEN icursor FOR
			SELECT CONCAT(lpad(item_group_id::text, 2, '0'), ' : ', item_group_name) AS item_name FROM public.item_group_master WHERE status = true ORDER BY item_group_id;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT concat(substring(item_code, 3, 10), ' : ', item_tname) AS item_name
				FROM public.item_master
				WHERE item_group_id = left(iacc_year,2)::integer AND item_status = true AND status = true
				ORDER BY item_code;
			RETURN NEXT icursor;
		END IF;
		
	ELSIF (iflag = 41)
	THEN
		OPEN icursor FOR
		SELECT item_id FROM item_master WHERE item_code = iacc_year AND status = true AND item_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 42)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM contract_items WHERE contract_id = ivoucher_no ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 43)	--einvoice detail
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN (SAL.gstn_json is null AND COMP.einvoice_applicable AND CUST.gst_type = 'Regular') THEN true ELSE false END AS einvoice
			FROM sales SAL
				 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		--SELECT bill_refno, gstn_json FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 44)	--update einvoice detail
	THEN
		UPDATE sales SET gstn_json = iremarks::json WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 45)	--(49) customer balance detail (change flag 49 for parallel field change)
	THEN
		OPEN icursor FOR
		SELECT
			CUST.debit_limit, CUST.debit_allowed, CUST.debit_days, CUST.overdue_billing,
			MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			COUNT(RB.*) filter (WHERE RB.balance > 0) AS total_bills,
			COUNT(RB.*) filter (WHERE RB.balance > 0 AND RB.due_date <= current_date) AS due_bills,
			SUM(RB.balance) AS total_balance,
			SUM(CASE WHEN RB.due_date <= current_date THEN RB.balance ELSE 0 END) AS due_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.debit_limit > 0) THEN (CUST.debit_limit - COALESCE(SUM(RB.balance), 0)) END AS available_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.bills_limit > 0) THEN (CUST.bills_limit - COALESCE(COUNT(RB.*) filter (where RB.balance > 0), 0)) END AS available_bills
		FROM 
			public.customers CUST
			LEFT JOIN LATERAL (
				SELECT origin_voucher, bill_date, due_date, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = isale_cust_id AND
					CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END AND origin_voucher != ivoucher_no
					GROUP BY origin_voucher, bill_date, due_date
			) RB ON true
		WHERE
			CUST.cust_id = isale_cust_id
		GROUP BY
			CUST.debit_allowed, CUST.debit_limit, CUST.bills_limit, CUST.debit_days, CUST.overdue_billing;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 46)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM contract_items WHERE contract_id = ivoucher_no ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 47)	--update delivery status (sales validation screen)
	THEN		
		UPDATE sales
			SET del_taken = true, bill_del = true,
				packed_by = string_to_array(ipacked_by,',')::int[],
			 	supervisor_id = string_to_array(isupervisor_id,',')::int[]
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 48)	--mainwindow.cpp  tender entry
	THEN
		SELECT * INTO temprow FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true;
	
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (SELECT tender_ledger FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
		
		UPDATE public.sales
			SET credit_amount = icredit_amount, surcharge_amt = isurcharge_amt,
				tender_amt = itender_amt, refund_amt = irefund_amt, sales_valid = true
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (icredit_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
			 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
			 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
			 	VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5,
						temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
						temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date,
						temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
			 			temprow.bill_amt, icredit_amount, true, temprow.bill_refno,
						isession_id, temprow.user_id, temprow.remarks);
		END IF;			
			
		FOREACH voucherXML in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES(temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date,
					   temprow.bill_refno, temprow.sale_date, temprow.bill_refno, null,
					   (xpath('//voucher_crdr/text()', voucherXML))[1],
					   ((xpath('//ledger_code/text()', voucherXML))[1]::text)::integer,
				   	   ((xpath('//opp_ledger_code/text()', voucherXML))[1]::text)::integer,
				   	   ((xpath('//amount/text()', voucherXML))[1]::text)::numeric, 'Y',
				   	   (xpath('//remarks/text()', voucherXML))[1], true, isession_id);
		END LOOP;
			
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv FROM public.loyaltysch_list WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0,
							-((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
							-(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2),
							0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						ls_points = ls_points - (((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2)
					WHERE ls_id = 1 AND ls_cust_id = isale_cust_id;						
						
			ELSIF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 5)	--sales return redemption
			THEN
				FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		temprow.voucher_no, acc_year, company_id, 5, temprow.sale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 	0, true, remarks, true, temprow.user_id, isession_id, temprow.bill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, temprow.company_id, temprow.voucher_no, temprow.sale_date,
						temprow.bill_refno, temprow.sale_cust_id,
					    ((xpath('//tender_type/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_id/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
					    ((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						temprow.user_id, true, isession_id, temprow.counter,
					  	(xpath('//card_bank/text()', ixml))[1],
						(xpath('//card_no/text()', ixml))[1],
					  	((xpath('//card_expiry/text()', ixml))[1]::text)::date,
						(xpath('//card_payrefno/text()', ixml))[1]);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 49)	-- credit limit based on customer type
	THEN
		OPEN icursor FOR
		SELECT
			CTYPE.debit_limit, CTYPE.debit_allowed, CTYPE.debit_days, CTYPE.overdue_billing,
			MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			COUNT(RB.*) filter (WHERE RB.balance > 0) AS total_bills,
			COUNT(RB.*) filter (WHERE RB.balance > 0 AND RB.due_date <= current_date) AS due_bills,
			SUM(RB.balance) AS total_balance,
			SUM(CASE WHEN RB.due_date <= current_date THEN RB.balance ELSE 0 END) AS due_balance,
			CASE WHEN (CTYPE.debit_allowed AND CTYPE.debit_limit > 0) THEN (CTYPE.debit_limit - COALESCE(SUM(RB.balance), 0)) END AS available_balance,
			CASE WHEN (CTYPE.debit_allowed AND CTYPE.bills_limit > 0) THEN (CTYPE.bills_limit - COALESCE(COUNT(RB.*) filter (where RB.balance > 0), 0)) END AS available_bills
		FROM 
			public.customers CUST
			INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			LEFT JOIN LATERAL (
				SELECT origin_voucher, bill_date, due_date, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code IN (SELECT cust_id FROM customers WHERE cust_type = CUST.cust_type) AND
					CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END AND origin_voucher != ivoucher_no
					GROUP BY origin_voucher, bill_date, due_date
			) RB ON true
		WHERE
			CUST.cust_id = isale_cust_id
		GROUP BY
			CTYPE.debit_allowed, CTYPE.debit_limit, CTYPE.bills_limit, CTYPE.debit_days, CTYPE.overdue_billing;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 50)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 51)	--select last counter bill
	THEN
		OPEN icursor FOR
		SELECT voucher_no FROM public.sales WHERE acc_year=iacc_year AND counter=icounter AND status = true ORDER BY voucher_no DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 52)	--select voucher no using bill no
	THEN
		OPEN icursor FOR
		SELECT voucher_no, status, sales_valid, sale_type, sale_cust_id, company_id
			FROM public.sales
			WHERE acc_year = iacc_year AND bill_refno = ibill_refno;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fsales(integer, bigint, character, integer, timestamp without time zone, integer, integer, text, text, text, character varying, character varying, bigint, bigint, date, integer, integer, character varying, date, character varying, character varying, character varying, integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, integer, boolean, boolean, boolean, boolean, boolean, boolean, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, character varying, numeric, numeric, integer, boolean, integer, character varying, boolean, character varying, character varying, character varying, character varying, boolean, character varying, numeric, bigint, numeric, numeric, numeric, numeric, numeric, character varying, character varying, character varying, character varying, character varying, character varying)
    OWNER TO postgres;


DROP FUNCTION public.fpurchase;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ipur_no character varying DEFAULT NULL::character varying,
	ipur_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipur_supplier integer DEFAULT NULL::integer,
	iinvoice_no character varying DEFAULT NULL::character varying,
	iinvoice_date date DEFAULT NULL::date,
	iinvoice_amt numeric DEFAULT NULL::numeric,
	ipo_voucher integer DEFAULT NULL::integer,
	ipo_no character varying DEFAULT NULL::character varying,
	ipo_date date DEFAULT NULL::date,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	ipaid_flag character varying DEFAULT NULL::character varying,
	ipay_due_date date DEFAULT NULL::date,
	ibill_type character varying DEFAULT NULL::character varying,
	igross_amt numeric DEFAULT NULL::numeric,
	itax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	isch_disc_amt numeric DEFAULT NULL::numeric,
	iaddl_disc_amt1 numeric DEFAULT NULL::numeric,
	iaddl_disc_amt2 numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ipayable_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	ipur_value numeric DEFAULT NULL::numeric,
	ipur_diff_amt numeric DEFAULT NULL::numeric,
	itransport_name character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	idriver_name character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	iloadman_bata_type character varying DEFAULT NULL::character varying,
	iloadman_bata numeric DEFAULT NULL::numeric,
	iloadman_bata_amt numeric DEFAULT NULL::numeric,
	ipur_agent integer DEFAULT NULL::integer,
	iagent_comm numeric DEFAULT NULL::numeric,
	iagent_comm_type character varying DEFAULT NULL::character varying,
	iagent_comm_amt numeric DEFAULT NULL::numeric,
	imiller_comm numeric DEFAULT NULL::numeric,
	imiller_comm_type character varying DEFAULT NULL::character varying,
	imiller_comm_amt numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iopp_ledger integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	idetailxml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iownfreight_charge numeric DEFAULT NULL::numeric,
	ireal_purchase boolean DEFAULT NULL::boolean,
	ifreight_affect_cd boolean DEFAULT NULL::boolean,
	ireverse_charge boolean DEFAULT NULL::boolean,
	iprepared character varying DEFAULT NULL::character varying,
	icdaffect_tax boolean DEFAULT NULL::boolean,
	itcs_perc numeric DEFAULT NULL::numeric,
	itcs_amt numeric DEFAULT NULL::numeric,
	ipurchase_rcid integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	itransporter_id integer DEFAULT NULL::integer,
	ilog_remarks character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE voucherslno INTEGER;
DECLARE purid       INTEGER;
DECLARE ixml		XML;
DECLARE batchxml	XML;

DECLARE purrec      RECORD;
DECLARE temprec     RECORD;
DECLARE tempstkrec  RECORD;
DECLARE purchaseqty NUMERIC;
DECLARE balanceqty  NUMERIC;
DECLARE stkarray    BIGINT[];

DECLARE otherstate  BOOLEAN;
DECLARE closeorder	BOOLEAN;
DECLARE loyaltypv	NUMERIC;
DECLARE godownid    INTEGER;

DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN conf_value = 'No' THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);		

		IF NOT EXISTS(SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
			ipur_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);
			SELECT false AS copy_status INTO purrec;
		
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 3, ivoucher_no, voucherslno, ipur_date,
						ipur_no, iinvoice_date, iinvoice_no, ipayable_amt, ipur_supplier, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
			UPDATE purchase_order_details
				SET del_qty = del_qty - (PUR.recd_qty + PUR.free_qty),
					po_completed = CASE WHEN (del_qty - (PUR.recd_qty + PUR.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
				FROM purchase_details PUR
				WHERE purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PUR.po_detail_id AND
					  PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true;

			UPDATE purchase_orders
				SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
					del_items_count = POD.del_items_count
				FROM
					purchases PUR
					INNER JOIN LATERAL(
						SELECT coalesce(COUNT(*), 0) AS del_items_count
							FROM purchase_order_details
							WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
					) POD ON true
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true AND
					  purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
			UPDATE acc_voucher_header
				SET	voucher_date = ipur_date, bill_date	= iinvoice_date, bill_refno = iinvoice_no,
					bill_amount = ipayable_amt, ledger_code = ipur_supplier, user_id = iuser_id,
					counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
				
			SELECT * INTO purrec FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
			DELETE FROM acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_ledger_notes WHERE voucher_no = ivoucher_no;
			DELETE FROM deleted_transactions WHERE voucher_no = ivoucher_no;
		END IF;
		
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 29 AND conf_value = 'Yes' AND iremarks != '')
		THEN
			INSERT INTO public.acc_ledger_notes(
				voucher_no, voucher_date, ledger_code, ledger_notes, user_id, counter, status)
				VALUES (ivoucher_no, ipur_date, ipur_supplier, iremarks, iuser_id, icounter, true);
		END IF;	
		
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipur_date, ipur_no, ipur_supplier, ipo_voucher, ipo_no,
				   	ipo_date, iinvoice_no, iinvoice_date, iinvoice_amt, iitems_count, ibags_count, itotal_weight,
				   	igross_amt, itax_amt, icess_amt, iitem_disc_amt, isch_disc_amt, iaddl_disc_amt1,
				   	iaddl_disc_amt2, icash_disc_perc, icash_disc_amt, icdaffect_tax, iround_off, ipayable_amt,
				   	ifreight_charge, iownfreight_charge, ifreight_affect_cd, iloading_charge, iother_charge,
				   	string_to_array(iloadman_id, ',')::int[], iloadman_bata_type, iloadman_bata,
			 		iloadman_bata_amt, ipur_agent, iagent_comm, iagent_comm_type, iagent_comm_amt,
					imiller_comm, imiller_comm_type, imiller_comm_amt, ipur_value, ipur_diff_amt,
					itransport_name, ivehicle_no, idriver_name, ireal_purchase, ibill_type, ipaid_flag,
					ipay_due_date, ireverse_charge, iremarks, true, iuser_id, icounter, itcs_perc, itcs_amt,
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id) RETURNING pur_id INTO purid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					

		IF (ibill_type = 'Credit')
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status, user_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, 'P', 0, 'Cr', ivoucher_no,
						ipur_supplier, iinvoice_date, iinvoice_no, ipay_due_date, ipayable_amt, ipayable_amt,
						true, CASE WHEN ireal_purchase THEN 'A/C' ELSE '' END);
		END IF;

		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, iinvoice_date,
					   iinvoice_no, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;

		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml)) 
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				INSERT INTO public.purchase_details(
					voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec, bag_amt)
					VALUES(ivoucher_no, purid, iacc_year, ((xpath('//poid/text()', ixml))[1]::text)::integer,						   
					 	  	((xpath('//poqty/text()', ixml))[1]::text)::numeric, ((xpath('//porate/text()', ixml))[1]::text)::numeric,
					 	  	((xpath('//slno/text()', ixml))[1]::text)::integer, (xpath('//barcode/text()', ixml))[1],
					 	  	((xpath('//itemid/text()', ixml))[1]::text)::integer, ((xpath('//unitid/text()', ixml))[1]::text)::integer,
					 		((xpath('//weight/text()', ixml))[1]::text)::numeric, (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
					 		((xpath('//stock/text()', ixml))[1]::text)::numeric, ((xpath('//batchdate/text()', batchxml))[1]::text)::date,
					 		(xpath('//batchno/text()', batchxml))[1], (xpath('//serialNo/text()', batchxml))[1], 
					 		((xpath('//expirydate/text()', batchxml))[1]::text)::date, ((xpath('//billqty/text()', ixml))[1]::text)::numeric,
					 		((xpath('//qty/text()', batchxml))[1]::text)::numeric, ((xpath('//freeqty/text()', batchxml))[1]::text)::numeric,
					 		((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//disperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//disamt/text()', ixml))[1]::text)::numeric, ((xpath('//schperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//schamt/text()', ixml))[1]::text)::numeric, ((xpath('//adisamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cdperc/text()', ixml))[1]::text)::numeric, ((xpath('//cdamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//gross/text()', ixml))[1]::text)::numeric, ((xpath('//taxperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//taxamt/text()', ixml))[1]::text)::numeric, 
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxamt/text()', ixml))[1]::text)::numeric END,
					 		((xpath('//cessperc/text()', ixml))[1]::text)::numeric, ((xpath('//cessunit/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric,
					 		((xpath('//diffqty/text()', ixml))[1]::text)::numeric, ((xpath('//diffamt/text()', ixml))[1]::text)::numeric,					 
					 		((xpath('//supfreight/text()', ixml))[1]::text)::numeric, ((xpath('//loading/text()', ixml))[1]::text)::numeric,
					 		((xpath('//unloading/text()', ixml))[1]::text)::numeric, ((xpath('//others/text()', ixml))[1]::text)::numeric,
					 		((xpath('//ownfreight/text()', ixml))[1]::text)::numeric, ((xpath('//commision/text()', ixml))[1]::text)::numeric,
					 		((xpath('//cost/text()', ixml))[1]::text)::numeric, ((xpath('//ratewot/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profita/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitc/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					 		((xpath('//mrp/text()', ixml))[1]::text)::numeric, ((xpath('//min/text()', ixml))[1]::text)::numeric,
					 		(xpath('//remarks/text()', ixml))[1], true, ((xpath('//old_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//old_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//old_pricec/text()', ixml))[1]::text)::numeric,
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric);
			END LOOP;
		END LOOP;
		
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT
				ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 	PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 	PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 	PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks
				FROM
					public.purchase_details PD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM
			 		purchase_details PD
			 		INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND
			 		  ITEM.service_item = false);
			
		IF (loyaltypv > 0)
		THEN
			UPDATE item_master
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
				FROM purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND
				      item_master.item_id = PD.item_id;
		END IF;
		
		UPDATE public.purchase_order_details
			SET del_qty = del_qty + (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty + (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM purchase_details PD
			WHERE purchase_order_details.acc_year = iacc_year AND PD.status = true AND
				  purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = CASE WHEN closeorder = true THEN true ELSE (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END) END,
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND
				purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;				

		--Update sales price automatically when purchase made
		iremarks := (SELECT price_fixing FROM companys WHERE comp_id = icompany_id);
		IF (iremarks = 'Update Sales Price When Purchase')
		THEN			
			FOR temprow IN
				SELECT PD.item_id, PD.unit_id, PD.cost_price, PD.sales_profita, PD.sales_profitb,
					   PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec, PD.max_price,
					   PD.min_price, RATE.serial_id, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				SELECT faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>temprow.serial_id) INTO originalrec;
				UPDATE public.item_unit_rates
					SET cost_price = temprow.cost_price, sales_profita = temprow.sales_profita,
						sales_profitb = temprow.sales_profitb, sales_profitc = temprow.sales_profitc,
						sales_pricea = temprow.sales_pricea, sales_priceb = temprow.sales_priceb,
						sales_pricec = temprow.sales_pricec, max_price = temprow.max_price,
						min_price = temprow.min_price
					WHERE item_id = temprow.item_id AND unit_id = temprow.unit_id;
				PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>temprow.serial_id, ilog_keyname=>temprow.item_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END LOOP;
		ELSIF (iremarks = 'Open Change Selling when Purchase' OR iremarks = 'Update Only Cost Price When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = PD.cost_price
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no AND
				      item_unit_rates.item_id = PD.item_id AND item_unit_rates.unit_id = PD.unit_id;
		END IF;
		
		--change selling price of exisiting mrp based stocks
		UPDATE public.stocks
			SET sales_pricea = PD.sales_pricea, sales_priceb = PD.sales_priceb, sales_pricec = PD.sales_pricec
			FROM public.purchase_details PD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			WHERE PD.acc_year = iacc_year AND PD.status = true AND ITEM.batch_config != 2 AND
				  PD.voucher_no = ivoucher_no AND stocks.item_id = PD.item_id AND
				  stocks.unit_id = PD.unit_id AND stocks.max_price = PD.max_price;
				
		--packing item stock updation
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			FOR temprec IN
				SELECT PACK.item_id AS packing_itemid, PACK.item_ename, PD.recd_qty
					FROM public.purchase_details PD
					     INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
						 INNER JOIN public.item_master PACK ON PACK.item_id = ANY(ITEM.packing_item)
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.packing_item is not null
    		LOOP
				purchaseqty = temprec.recd_qty;
				balanceqty = 0;
				
				SELECT CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END,
					   STOCK.total_stock
					INTO stkarray, iround_off
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS total_stock
							FROM stocks
							WHERE acc_year = iacc_year AND godown_id = ipur_supplier AND item_id = temprec.packing_itemid
						)STOCK;
						
				IF (stkarray is null OR iround_off < purchaseqty) THEN
					RAISE EXCEPTION  '%1 ==> Packing item not having enough stock, available stock = %', temprec.item_ename, iround_off;
					RETURN;
				END IF;
						
				FOR tempstkrec IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (purchaseqty <= tempstkrec.stock OR stkarray[array_length(stkarray, 1)] = tempstkrec.stock_id)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					INSERT INTO public.delivery
						(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno,
						 bill_refno, stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price,
						 pur_price_wot, batch_no)
						VALUES (ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no,
								iinvoice_no, tempstkrec.stock_id, tempstkrec.godown_id, tempstkrec.item_id,
								tempstkrec.unit_id, -balanceqty, tempstkrec.cost_price, tempstkrec.sales_pricea,
								tempstkrec.pur_price_wot, tempstkrec.batch_no);
								
					UPDATE stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = iacc_year AND stock_id = tempstkrec.stock_id;
						
			 		EXIT WHEN purchaseqty = 0;
				END LOOP;
			END LOOP;
		END IF;
		
		--sticker printing from purchase entry
		ireal_purchase = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 27 AND conf_value = 'Yes')
		THEN
			SELECT ITEM.barcode_sticker INTO ireal_purchase
				FROM purchase_details PUR
					 INNER JOIN item_master ITEM ON ITEM.item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND ITEM.barcode_sticker = true LIMIT 1;
		END IF;
		
		--change bom price from purchase entry
		ireverse_charge = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 15 AND conf_value = 'Yes')
		THEN
			SELECT true INTO ireverse_charge
				FROM purchase_details PUR
					 INNER JOIN item_product_boms RAW ON RAW.bom_item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no LIMIT 1;
		END IF;
		
		OPEN icursor FOR
		SELECT
			ivoucher_no AS voucher_no, ipur_no AS pur_no, ireal_purchase AS print_sticker,
			ireverse_charge AS bom_price, (CASE WHEN iremarks = 'Open Change Selling when Purchase' THEN true ELSE false END) AS update_price;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) -- select purchase
	THEN
		OPEN icursor FOR
		SELECT
			PUR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS supplier_name,
			LMAN.loadman_name, AGENT.agent_name			
			FROM 
				public.purchases PUR
				INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				LEFT JOIN purchase_agents AGENT ON AGENT.agent_id = PUR.pur_agent
				LEFT JOIN LATERAL (
					SELECT array_to_string(array_agg(emp_name), ',') AS loadman_name
						FROM public.employee_master WHERE emp_id = ANY(PUR.loadman_id)
				) LMAN ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) -- purchase detail
	THEN
		OPEN icursor FOR
		SELECT
			PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
			PD.billed_qty, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty, PD.unit_id, PD.item_rate,
			PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
			PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
			PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
			PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
			PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
			PD.max_price, PD.min_price, PD.remarks, PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count, RATE.profit_type, RATE.roundoff,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, PD.bag_amt,
			PD.old_pricea, PD.old_priceb, PD.old_pricec, '' AS po_item_name, '' AS rate_kg, ITEM.item_code
			FROM
				public.purchase_details PD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
			WHERE
				PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			GROUP BY
				PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
				PD.billed_qty, PD.unit_id, PD.item_rate, ITEM.item_tname, ITEM.item_ename, PD.old_pricea, PD.old_priceb,
				PD.old_pricec, PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
				PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
				PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
				PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
				PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec, ITEM.item_code,
				PD.max_price, PD.min_price, PD.remarks, PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt,
				ITEM.batch_config, UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) -- delete 
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
		UPDATE public.purchase_order_details
			SET del_qty = del_qty - (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty - (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				 
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		--DELETE FROM purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 3, pur_date, invoice_no, payable_amt, pur_supplier, current_date, iremarks, user_id, iuser_id
				FROM purchases
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE public.purchase_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.purchases SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING invoice_no INTO iinvoice_no;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, iuser_id=>iuser_id, ilog_remarks=>iremarks);		

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
	
	ELSIF (iflag = 5) -- podetail ss
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS po_item_name,
			DETAIL.po_detail_id, DETAIL.batch_no, (DETAIL.po_qty - DETAIL.del_qty) AS pending_qty, DETAIL.unit_id, UNIT.unit_desc,
			(DETAIL.item_rate/DETAIL.item_weight) AS rate_kg, DETAIL.batch_no, to_char(DETAIL.batch_date, 'dd/MM/yyyy') AS batch_date
		FROM
			purchase_order_details DETAIL			
			INNER JOIN item_master ITEM ON ITEM.item_id = DETAIL.item_id
			INNER JOIN units UNIT ON UNIT.unit_id = DETAIL.unit_id
		WHERE
			DETAIL.po_detail_id = icompany_id;
		RETURN NEXT icursor;
				 
	ELSIF (iflag = 6)	--Select Supplier
	THEN
		OPEN icursor FOR
		SELECT 
			SUP.credit_days, SUP.cash_disc_perc,
			(SELECT COUNT(*) FROM purchase_orders WHERE acc_year = iacc_year AND supplier_id = SUP.sup_id AND po_completed = false AND status = true) AS pocount,
			(SELECT COUNT(*) FROM acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount
			FROM
				suppliers SUP
			WHERE
				SUP.sup_id = ipur_supplier;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 7)	--select po
	THEN
		OPEN icursor FOR
		SELECT 
			PO.voucher_no, PO.po_no, PO.po_date, PO.agent_id,
			(SELECT agent_name FROM purchase_agents WHERE agent_id = PO.agent_id)
			FROM 
				purchase_orders PO
			WHERE
				PO.acc_year = iacc_year AND PO.voucher_no = ipo_voucher AND PO.status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 8)	--select po detail
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, po_det_id
			FROM purchase_order_details
			WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND po_completed = false AND status = true
			ORDER BY item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 9) --find existing invoiceno
	THEN
		OPEN icursor FOR
		SELECT 1 FROM purchases WHERE acc_year = iacc_year AND company_id = icompany_id AND pur_supplier = ipur_supplier AND lower(invoice_no) = lower(iinvoice_no) AND voucher_no != ivoucher_no AND status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 10)	--item detail
	THEN
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			SELECT SUM(IUR.cost_price) AS cost_price INTO iother_charge
				FROM item_master ITEM
		 			 INNER JOIN item_unit_rates IUR ON IUR.item_id = ANY(ITEM.packing_item)
				WHERE ITEM.item_id = ibags_count;
		END IF;
	
		SELECT true INTO ifreight_affect_cd FROM public.ean_codes WHERE lower(ean_code) = lower(iinvoice_no);
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ipo_voucher > 0 THEN POD.item_rate ELSE PUR.item_rate END AS item_rate,
			CASE WHEN ipo_voucher > 0 THEN POD.disc_perc ELSE PUR.disc_perc END AS disc_perc,
			CASE WHEN ipo_voucher > 0 THEN POD.sch_disc_perc ELSE PUR.sch_disc_perc END AS sch_disc_perc,
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code,
			ITEM.shortage_qty, ITEM.item_com_code, ITEM.batch_config, RATE.profit_type, RATE.sales_profita,
			RATE.sales_profitb, RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec,
			RATE.min_price, RATE.max_price, RATE.unit_id, RATE.roundoff, UNIT.unit_desc, UNIT.decimal_count,
			UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.godown_id, GDN.godown_name,
			ifreight_affect_cd AS eancode, EAN.ean_code AS barcode, STK.total_stock, RATE.cost_price,
			iother_charge AS bag_cost
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND CASE WHEN iitems_count > 0 THEN RATE.unit_id = iitems_count ELSE RATE.unit_slno = 0 END
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
				LEFT JOIN LATERAL (
					SELECT PD.item_rate, PD.disc_perc, PD.sch_disc_perc
						FROM public.purchase_details PD
							 INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
						WHERE PUR.company_id = icompany_id AND PD.item_id = RATE.item_id AND unit_id = RATE.unit_id AND PUR.status = true
						ORDER BY PUR.invoice_date DESC LIMIT 1
				) PUR ON true
				LEFT JOIN LATERAL (
					SELECT (po_qty - del_qty) AS order_qty, free_qty, item_rate, disc_perc,
							sch_disc_perc, po_det_id
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND status = true AND
							  CASE WHEN ipayable_amt > 0 THEN po_det_id = ipayable_amt ELSE item_id = RATE.item_id AND unit_id = RATE.unit_id END
				) POD ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = ibags_count LIMIT 1
				) EAN ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS total_stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = RATE.item_id AND unit_id = RATE.unit_id
				) STK ON true
			WHERE
				ITEM.item_id = ibags_count;
					 
	ELSIF (iflag = 11)	--insert barcode
	THEN
		INSERT INTO public.ean_codes(
			item_id, item_unit, ean_code, status)
			VALUES (ibags_count, iitems_count, iinvoice_no, true);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	----existence of payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT
			PD.item_slno, PD.godown_id, GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date,
			PD.expiry_date, PD.recd_qty, PD.free_qty
			FROM
				purchase_details PD
				INNER JOIN godowns GDN ON GDN.godown_id = PD.godown_id
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			ORDER BY PD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--copy invoice
	THEN
		IF EXISTS (SELECT 1 FROM purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND copy_status = true)
		THEN
			RAISE EXCEPTION 'This invoice detail already copied';
			return;
		END IF;
		
		SELECT pur_supplier, pur_date, invoice_no INTO ipur_supplier, ipur_date, iinvoice_no FROM purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
		ipur_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);	
	
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			(SELECT acc_year, icompany_id, voucher_code, voucher_no, voucherslno, voucher_date,			 
				ipur_no, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter
			 	FROM acc_voucher_header
				WHERE acc_year = iacc_year AND trans_id = ipo_voucher) RETURNING trans_id INTO ivoucher_no;
						
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id)
			(SELECT ivoucher_no, acc_year, icompany_id, pur_date, ipur_no, pur_supplier, 0, 0, po_date,
				invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt,
			 	tax_amt, cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2,
			 	cash_disc_perc, cash_disc_amt, cdaffect_tax, round_off, payable_amt, freight_charge,
			 	ownfreight_charge, freight_affect_cd, loading_charge, other_charge, loadman_id,
			 	loadman_bata_type, loadman_bata, loadman_bata_amt, pur_agent, agent_comm, agent_comm_type,
			 	agent_comm_amt, miller_comm, miller_comm_type, miller_comm_amt, pur_value, pur_diff_amt,
			 	transport_name, vehicle_no, driver_name, true, bill_type, paid_flag, pay_due_date,
			 	reverse_charge, remarks, status, user_id, counter, tcs_perc, tcs_amt, purchase_rcid, session_id
				FROM purchases
				WHERE acc_year = iacc_year AND voucher_no = ipo_voucher) RETURNING pur_id INTO purid;			

			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, trans_type,
					on_acc_no, cr_dr, ivoucher_no, ledger_code, bill_date, bill_refno, due_date, bill_amount,
					payable, status
					FROM acc_pendings
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND cr_dr = 'Cr');
				
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id
					FROM acc_vouchers
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
				
			INSERT INTO public.purchase_details(
				voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
				item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
				expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
				sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
				cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
				cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
				other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
				sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
				min_price, remarks, status, old_pricea, old_priceb, old_pricec)
				(SELECT ivoucher_no, purid, acc_year, 0, 0, 0, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec
					FROM purchase_details
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
					
		INSERT INTO stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT ivoucher_no, acc_year, ipur_date, icompany_id, pur_det_id, ipur_no, item_eancode,
			 	godown_id, item_id, unit_id, (recd_qty+free_qty), cost_price, sales_pricea,
			 	sales_priceb, sales_pricec, max_price, min_price, pur_price_wot, batch_date,
			 	batch_no, serial_no, expiry_date, remarks
				FROM purchase_details
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM purchase_details PD
			 		 INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   											   STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		UPDATE purchases SET copy_status = true WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 21)	--complete ledger note
	THEN
		UPDATE acc_ledger_notes SET status = false WHERE note_id = icompany_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--copy company
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND comp_id != icompany_id ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_purchase, ITEM.item_ename, ITEM.item_status
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(iinvoice_no) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--check has return
	THEN
		OPEN icursor FOR
		SELECT true FROM purchase_return WHERE pur_voucherno = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fbank_details;

CREATE OR REPLACE FUNCTION public.fbank_details(
	iflag integer DEFAULT NULL::integer,
	ibank_id integer DEFAULT NULL::integer,
	ibank_name character varying DEFAULT NULL::character varying,
	iacc_number character varying DEFAULT NULL::character varying,
	iacc_holder character varying DEFAULT NULL::character varying,
	ibranch_name character varying DEFAULT NULL::character varying,
	iifsc_code character varying DEFAULT NULL::character varying,
	icheque_book boolean DEFAULT NULL::boolean,
	icheque_print_style integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	iupi_qrcode character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM bank_details WHERE bank_id = ibank_id) 
		THEN
			SELECT COALESCE(max(bank_id),0)+1 INTO ibank_id FROM bank_details;
			INSERT INTO public.bank_details(
				bank_id, bank_name, acc_number, acc_holder, branch_name, ifsc_code, cheque_book,
				cheque_print_style, status, upi_qrcode)
				VALUES (ibank_id, ibank_name, iacc_number, iacc_holder, ibranch_name, iifsc_code, icheque_book,
						icheque_print_style, true, iupi_qrcode);
		ELSE
			UPDATE public.bank_details
				SET bank_name = ibank_name, acc_number = iacc_number, acc_holder = iacc_holder,
					branch_name = ibranch_name, ifsc_code = iifsc_code, cheque_book = icheque_book,
					cheque_print_style = icheque_print_style, upi_qrcode = iupi_qrcode
				WHERE bank_id = ibank_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT ibank_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM bank_details WHERE bank_id = ibank_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN		
		UPDATE bank_details SET status = false WHERE bank_id = ibank_id;
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
	END IF;
END;
$BODY$;


DROP FUNCTION public.fcustomer;

CREATE OR REPLACE FUNCTION public.fcustomer(
	iflag integer DEFAULT NULL::integer,
	iledgercode integer DEFAULT NULL::integer,
	icompany integer DEFAULT NULL::integer,
	iareaid integer DEFAULT NULL::integer,
	icusttype integer DEFAULT NULL::integer,
	ienglishname character varying DEFAULT NULL::character varying,
	ishortcode character varying DEFAULT NULL::character varying,
	ienglishadd1 character varying DEFAULT NULL::character varying,
	ienglishadd2 character varying DEFAULT NULL::character varying,
	ienglishadd3 character varying DEFAULT NULL::character varying,
	ipincode character varying DEFAULT NULL::character varying,
	ilandmark character varying DEFAULT NULL::character varying,
	istatecode character varying DEFAULT NULL::character varying,
	igsttype character varying DEFAULT NULL::character varying,
	igstinno character varying DEFAULT NULL::character varying,
	imobileno1 character varying DEFAULT NULL::character varying,
	imobileno2 character varying DEFAULT NULL::character varying,
	itelephoneno character varying DEFAULT NULL::character varying,
	iemailid character varying DEFAULT NULL::character varying,
	iregionalname character varying DEFAULT NULL::character varying,
	iregionaladd1 character varying DEFAULT NULL::character varying,
	iregionaladd2 character varying DEFAULT NULL::character varying,
	iregionaladd3 character varying DEFAULT NULL::character varying,
	icreditallowed boolean DEFAULT NULL::boolean,
	icreditdays integer DEFAULT NULL::integer,
	icreditlimit numeric DEFAULT NULL::numeric,
	ibillslimit integer DEFAULT NULL::integer,
	isortorder integer DEFAULT NULL::integer,
	isms boolean DEFAULT NULL::boolean,
	ioverduebilling boolean DEFAULT NULL::boolean,
	ifreight boolean DEFAULT NULL::boolean,
	iloading boolean DEFAULT NULL::boolean,
	iunloading boolean DEFAULT NULL::boolean,
	idiscount boolean DEFAULT NULL::boolean,
	ipromotion boolean DEFAULT NULL::boolean,
	iloyalty boolean DEFAULT NULL::boolean,
	istatus boolean DEFAULT NULL::boolean,
	iloyaltycardno character varying DEFAULT NULL::character varying,
	isalesman character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	iaadhar_no character varying DEFAULT NULL::character varying,
	icust_disc_perc numeric DEFAULT NULL::numeric,
	iprice_level integer DEFAULT NULL::integer,
	itcs_applicable boolean DEFAULT NULL::boolean,
	iuserid integer DEFAULT NULL::integer,
	idistance_km integer DEFAULT NULL::integer,
	ibirth_date date DEFAULT NULL::date,
	istate_name character varying DEFAULT NULL::character varying,
	iitcoll_exempted boolean DEFAULT NULL::boolean,
	iitcoll_type character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

--Customer Master *** Customer QuickView

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code=iledgercode)
		THEN			
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email, ledger_tel,
				ledger_phone, ledger_phone1, bill_balance, gst_no, gst_type, state_code, active_status, status,
				ledger_entry, state_name, itcoll_exempted, itcoll_type)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name, iitcoll_exempted, iitcoll_type) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name, itcoll_type, itcoll_exempted)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name, iitcoll_type, iitcoll_exempted);
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		
			UPDATE public.acc_ledgers
				SET company_id = icompany, acc_group = iareaid, ledger_ename = ienglishname,
					ledger_short = ishortcode, ledger_eadd1 = ienglishadd1, ledger_eadd2 = ienglishadd2,
					ledger_eadd3 = ienglishadd3, ledger_pincode = ipincode, ledger_tname = iregionalname,
					ledger_tadd1 = iregionaladd1, ledger_tadd2 = iregionaladd2, ledger_tadd3 = iregionaladd3,
					ledger_email = iemailid, ledger_tel = itelephoneno, ledger_phone = imobileno1,
					ledger_phone1 = imobileno2, gst_no = igstinno, gst_type = igsttype,
					active_status = istatus, state_code = istatecode, status = true,
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type
				WHERE ledger_code = iledgercode;

			UPDATE public.customers
				SET cust_company = icompany, area_id = iareaid, cust_type = icusttype, cust_ename = ienglishname,
					cust_short = ishortcode, cust_eadd1 = ienglishadd1, cust_eadd2 = ienglishadd2,
					cust_eadd3 = ienglishadd3, cust_pin = ipincode, cust_landmark = ilandmark,
					state_code = istatecode, gst_type = igsttype, gst_no = igstinno, cust_tel = itelephoneno,
					cust_phone1 = imobileno1, cust_phone2 = imobileno2, cust_email = iemailid,
					cust_tname = iregionalname, cust_tadd1 = iregionaladd1, cust_tadd2 = iregionaladd2,
					cust_tadd3 = iregionaladd3, debit_allowed = icreditallowed, debit_limit = icreditlimit,
					debit_days = icreditdays, overdue_billing = ioverduebilling, overdue_sms = isms,
					bills_limit = ibillslimit, freight_charge = ifreight, cooly = iloading,
					sort_order = isortorder, allow_promotion = ipromotion, allow_loyalty = iloyalty,
					cust_code = iloyaltycardno, allow_discount = idiscount, active_status = istatus,
					default_salesman = string_to_array(isalesman, ',')::int[], distance_km = idistance_km,
					pan_no = ipan_no, aadhar_no = iaadhar_no, price_level = iprice_level, status = true,
					cust_disc_perc = icust_disc_perc, tcs_applicable = itcs_applicable, modified_on = NOW(),
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type
				WHERE cust_id = iledgercode;
				
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledgercode;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT 
			CUST.*, AREA.area_name, CTYPE.type_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = CUST.default_salesman[1]) AS salesman_name
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			WHERE
				CUST.cust_id = iledgercode;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE customers SET active_status = false WHERE cust_id = iledgercode;
		UPDATE acc_ledgers SET active_status = false WHERE ledger_code = iledgercode;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 4)	--duplicate Mobile No
	THEN		
		OPEN icursor FOR
		SELECT 1 FROM customers WHERE cust_phone1 = imobileno1 AND cust_id != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 6)	--duplicate Customer Name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(ienglishname) AND ledger_code != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 7)	--customer bulk upload
	THEN
		IF NOT EXISTS (SELECT 1 FROM area_master WHERE area_name = ilandmark)
		THEN
			SELECT city_id INTO isortorder FROM city_master LIMIT 1;
			PERFORM farea(iflag:=1, iareaname:=ilandmark, icityid:=isortorder, iuserid:=iuserid);
			CLOSE icursor;
		END IF;
		SELECT area_id INTO iareaid FROM area_master WHERE area_name = ilandmark;
		SELECT type_id INTO icusttype FROM cust_types LIMIT 1;

		PERFORM fcustomer(iflag:=1, iledgercode:=iledgercode, icompany:=icompany, ienglishname:=ienglishname,
						  ishortcode:=ishortcode, ienglishadd1:=ienglishadd1, ienglishadd2:=ienglishadd2,
						  ienglishadd3:=ienglishadd3, ipincode:=ipincode, istatecode:=istatecode,
						  igsttype:=igsttype, igstinno:=igstinno, imobileno1:=imobileno1, imobileno2:=imobileno2,
						  itelephoneno:=itelephoneno, iregionalname:=iregionalname, iregionaladd1:=iregionaladd1,
						  iregionaladd2:=iregionaladd2, iregionaladd3:=iregionaladd3, icreditallowed:=icreditallowed,
						  icreditdays:=icreditdays, icreditlimit:=icreditlimit, ibillslimit:=ibillslimit,
						  isms:=isms, ioverduebilling:=ioverduebilling, ifreight:=ifreight, iloading:=iloading,
						  idiscount:=idiscount, ipromotion:=ipromotion, iloyalty:=iloyalty, istatus:=istatus,
						  iprice_level:=iprice_level, iuserid:=iuserid, icusttype:=icusttype, iareaid:=iareaid);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--cash discount entry
	THEN
		UPDATE customers SET allow_discount = (CASE WHEN allow_discount = true THEN false ELSE true END) WHERE cust_id = iledgercode;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--update customer detail from cell phone
	THEN
		SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		UPDATE customers
			SET cust_phone1 = imobileno1, cust_phone2 = imobileno2, pan_no = ipan_no, aadhar_no = iaadhar_no
			WHERE cust_id = iledgercode RETURNING cust_ename INTO ienglishname;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 10)	--save template
	THEN
		UPDATE public.configs SET conf_value = ienglishname WHERE conf_id = 77;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)	--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 77;
		RETURN icursor;
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fitem;

CREATE OR REPLACE FUNCTION public.fitem(
	iflag integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	iitem_comp_id integer DEFAULT NULL::integer,
	iitem_ename character varying DEFAULT NULL::character varying,
	iitem_tname character varying DEFAULT NULL::character varying,
	iitem_code character varying DEFAULT NULL::character varying,
	isupplier_id integer DEFAULT NULL::integer,
	iitem_group_id integer DEFAULT NULL::integer,
	iitem_category integer DEFAULT NULL::integer,
	iitem_section integer DEFAULT NULL::integer,
	ibatch_based boolean DEFAULT NULL::boolean,
	ibatch_config integer DEFAULT NULL::integer,
	iservice_item boolean DEFAULT NULL::boolean,
	iadd_cooly boolean DEFAULT NULL::boolean,
	iadd_freight boolean DEFAULT NULL::boolean,
	iitem_com_code character varying DEFAULT NULL::character varying,
	iproduct_image character varying DEFAULT NULL::character varying,
	iallow_purchase boolean DEFAULT NULL::boolean,
	iallow_sales boolean DEFAULT NULL::boolean,
	iallow_sales_return boolean DEFAULT NULL::boolean,
	iprice_list boolean DEFAULT NULL::boolean,
	iitem_retail_item boolean DEFAULT NULL::boolean,
	iallow_negative_stock boolean DEFAULT NULL::boolean,
	iallow_negative_so boolean DEFAULT NULL::boolean,
	idamagable_product boolean DEFAULT NULL::boolean,
	iexpiry_days integer DEFAULT NULL::integer,
	ihasoffer boolean DEFAULT NULL::boolean,
	iunitxml character varying DEFAULT NULL::character varying,
	ipricexml character varying DEFAULT NULL::character varying,
	ireorderxml character varying DEFAULT NULL::character varying,
	ibarcodexml character varying DEFAULT NULL::character varying,
	iitem_status boolean DEFAULT NULL::boolean,
	iallow_promo boolean DEFAULT NULL::boolean,
	iallow_loyalty boolean DEFAULT NULL::boolean,
	ishortage_qty numeric DEFAULT NULL::numeric,
	imin_saleqty numeric DEFAULT NULL::numeric,
	iweigh_scale boolean DEFAULT NULL::boolean,
	iproduct boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	iloyalty_pv numeric DEFAULT NULL::numeric,
	ifieldxml character varying DEFAULT NULL::character varying,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	itax_id integer DEFAULT NULL::integer,
	ibarcode_sticker boolean DEFAULT NULL::boolean,
	ipacking_item character varying DEFAULT NULL::character varying,
	icust_types character varying DEFAULT NULL::character varying,
	isort_order integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE tempxml			  XML;
DECLARE godownid          INTEGER;

DECLARE import_item_id    INTEGER;
DECLARE import_group_id   INTEGER;
DECLARE import_brand_id   INTEGER;
DECLARE import_unit_id    INTEGER;

DECLARE originalrec JSON;

BEGIN
	IF (iflag = 1)  --insert
	THEN               
		IF NOT EXISTS (SELECT 1 FROM item_master WHERE item_id = iitem_id)
		THEN
			INSERT INTO public.item_master
				(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[]) RETURNING item_id INTO iitem_id;
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);						
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>2, ilog_keyno=>iitem_id) INTO originalrec;
		
			DELETE FROM item_reorders WHERE item_id = iitem_id;
			DELETE FROM ean_codes WHERE item_id = iitem_id;
			DELETE FROM item_qty_rates WHERE item_id = iitem_id;
			
			UPDATE item_master
				SET item_comp_id = iitem_comp_id, item_code = iitem_code, item_ename = iitem_ename, 
					item_tname = iitem_tname,  item_group_id = iitem_group_id, item_com_code = iitem_com_code, 
					item_category = iitem_category, batch_based = ibatch_based, add_cooly = iadd_cooly, 
					allow_sales = iallow_sales, allow_purchase = iallow_purchase, allow_sales_return = iallow_sales_return, 
					allow_negative_stock = iallow_negative_stock, item_retail_item = iitem_retail_item, 
					add_freight = iadd_freight, price_list = iprice_list, batch_config = ibatch_config,
					supplier_id = isupplier_id, expiry_days = iexpiry_days, product_image = iproduct_image, 
					item_section = iitem_section, service_item = iservice_item, damagable_product = idamagable_product, 
					allow_negative_so = iallow_negative_so, hasoffer = ihasoffer, item_status = iitem_status,
					allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, shortage_qty = ishortage_qty,
					min_saleqty = imin_saleqty, weigh_scale = iweigh_scale, product = iproduct,
					loyalty_pv = iloyalty_pv, inclusive_tax = iinclusive_tax, tax_id = itax_id, 
					barcode_sticker = ibarcode_sticker, packing_item = string_to_array(ipacking_item,',')::int[],
					modified_on = NOW(), sort_order = isort_order, cust_types = string_to_array(icust_types,',')::int[]
				WHERE item_id = iitem_id;
				
			PERFORM faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
		END IF;			
		
		FOREACH tempXML in array xpath('//UnitList', XMLPARSE(CONTENT iunitxml))
		LOOP
			IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer)
			THEN
				INSERT INTO item_unit_rates(					
					unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit)					
					VALUES (((xpath('//unit_slno/text()', tempxml))[1]::text)::integer, iitem_id, ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
							((xpath('//godown_id/text()', tempxml))[1]::text)::integer, ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
							((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
							((xpath('//max_price/text()', tempxml))[1]::text)::numeric, ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
							((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric, ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
							((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric, (xpath('//profit_type/text()', tempxml))[1]::text,
							((xpath('//roundoff/text()', tempxml))[1]::text)::numeric, true,
						    ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean) RETURNING serial_id INTO iitem_group_id;
							
				PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>3, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
			ELSE
				SELECT faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer) INTO originalrec;
				
				--update unit id through out db
				IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer)
				THEN
					SELECT unit_id INTO iitem_group_id FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
					
					--UPDATE item_products SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE item_product_boms SET bom_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE bom_item_id = iitem_id AND bom_unit_id = iitem_group_id;
					--UPDATE item_reorders SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					UPDATE public.loyaltysch_gift SET gift_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE gift_item_id = iitem_id AND gift_unit_id = iitem_group_id;
					UPDATE public.loyaltysch_points SET lspt_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE lspt_item_id = iitem_id AND lspt_unit_id = iitem_group_id;
					--UPDATE loyalty_sales SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					UPDATE promotion_items SET promotion_uom = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE promotion_item = iitem_id AND promotion_uom = iitem_group_id;
					UPDATE promotion_offers SET ps_unit = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE ps_item = iitem_id AND ps_unit = iitem_group_id;
					UPDATE salesman_scheme_items SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE contract_items SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;

					--UPDATE physical_stock SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE production SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE production_consumption SET cons_mat_unit = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE cons_mat_id = iitem_id AND cons_mat_unit = iitem_group_id;
					--UPDATE delivery SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_order_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_return_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE quote_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sale_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sale_return_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sales_order_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;					
					--UPDATE stock_transfer_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE stocks SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
				END IF;
				
				UPDATE public.item_unit_rates
					SET unit_slno       = ((xpath('//unit_slno/text()', tempxml))[1]::text)::integer,					
						unit_id         = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
						godown_id       = ((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
						cost_price      = ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						child_conversion= ((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
						sales_profita   = ((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric,
						sales_pricea    = ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
						sales_profitb   = ((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric,
						sales_priceb    = ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
						sales_profitc   = ((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric,
						sales_pricec    = ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
						max_price       = ((xpath('//max_price/text()', tempxml))[1]::text)::numeric,
						min_price       = ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
						disc_perc       = ((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
						disc_qty        = ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
						addl_cess       = ((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric,
						profit_type     = (xpath('//profit_type/text()', tempxml))[1]::text,
						roundoff        = ((xpath('//roundoff/text()', tempxml))[1]::text)::numeric,
						big_unit        = ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean
					WHERE
						serial_id       = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
						
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE item_id = iitem_id AND ibatch_config = 0 AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;						
						
					PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END IF;
		END LOOP;
		
		IF (ibarcodexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//BarcodeList', XMLPARSE(CONTENT ibarcodexml))
			LOOP
				INSERT INTO ean_codes 
					(item_id, ean_code, item_unit, status)
					VALUES (iitem_id, (xpath('//ean_code/text()', tempxml))[1],
							((xpath('//item_unit/text()', tempxml))[1]::text)::integer, true);
			END LOOP;
		END IF;

		IF (ireorderxml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//ReorderList', XMLPARSE(CONTENT ireorderxml))
			LOOP
				INSERT INTO	item_reorders
					(godown_id, unit_id, min_level, max_level, reorder_level, reorder_type, item_id, status)
					VALUES (((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
							((xpath('//unit_id/text()', tempxml))[1]::text)::integer, 
							((xpath('//min_level/text()', tempxml))[1]::text)::numeric,
							((xpath('//max_level/text()', tempxml))[1]::text)::numeric,
							((xpath('//reorder_level/text()', tempxml))[1]::text)::numeric,
							(xpath('//reorder_type/text()', tempxml))[1], iitem_id, true);
			END LOOP;
		END IF;
		
		IF (ipricexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//QtyList', XMLPARSE(CONTENT ipricexml))
			LOOP
				INSERT INTO item_qty_rates
					(item_id, start_qty, end_qty, sales_pricea, sales_priceb, sales_pricec, status)
					VALUES (iitem_id, ((xpath('//start_qty/text()', tempxml))[1]::text)::numeric,
							((xpath('//end_qty/text()', tempxml))[1]::text)::numeric, 
							((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric, true);
			END LOOP;
		END IF;
		
	OPEN icursor FOR
	SELECT iitem_id;
	RETURN NEXT icursor;

	ELSIF (iflag = 2)  --select Item
	THEN
		OPEN icursor FOR		
		SELECT
			ITEM.*,
			(SELECT sup_name FROM suppliers WHERE sup_id = ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM item_group_master WHERE item_group_id = ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM item_categories WHERE category_id = ITEM.item_category) AS brand_name,
			(SELECT section_name FROM item_sections WHERE section_id = ITEM.item_section) AS section_name,
			(SELECT CASE WHEN ITEM.packing_item IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(item_ename), ','), ',') END FROM item_master WHERE item_id = ANY(ITEM.packing_item)) AS packing_name,
			(SELECT CASE WHEN ITEM.cust_types IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(type_name), ','), ',') END FROM cust_types WHERE type_id = ANY(ITEM.cust_types)) AS type_name
			FROM
				item_master ITEM
			WHERE
				ITEM.item_id = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --unit detail
	THEN
		OPEN icursor FOR		
		SELECT IUR.*, concat(UNIT.unit_desc, case when UNIT.unit_weight > 0 then concat('-',UNIT.unit_weight) end) AS unit_desc, GDN.godown_name
			FROM
				item_unit_rates IUR
				INNER JOIN units UNIT ON UNIT.unit_id  = IUR.unit_id			
				INNER JOIN godowns GDN ON GDN.godown_id = IUR.godown_id
			WHERE
				IUR.item_id = iitem_id
			ORDER BY
				IUR.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)  --qtywise sellings
	THEN
		OPEN icursor FOR		
		SELECT * FROM item_qty_rates WHERE item_id = iitem_id ORDER BY serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 5)  --reorder level
	THEN
		OPEN icursor FOR		
		SELECT
			REORDER.*, UNIT.unit_desc, GDN.godown_name
			FROM
				item_reorders REORDER
				INNER JOIN units UNIT ON UNIT.unit_id=REORDER.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id=REORDER.godown_id
			WHERE
				REORDER.item_id=iitem_id
			ORDER BY
				REORDER.serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 6)  --select barcodes
	THEN
		OPEN icursor FOR
		SELECT
			EAN.*, UNIT.unit_desc
			FROM
				ean_codes EAN
				INNER JOIN units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE
				EAN.item_id = iitem_id
			ORDER BY
				EAN.ean_id;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --delete
	THEN		
		UPDATE item_master SET item_status = false WHERE item_id = iitem_id;
		UPDATE item_reorders SET status = false WHERE item_id = iitem_id;
		UPDATE ean_codes SET status = false WHERE item_id = iitem_id;
		UPDATE item_qty_rates SET status = false WHERE item_id = iitem_id;
		UPDATE item_unit_rates SET status = false WHERE item_id = iitem_id;		
		PERFORM faudit_log(iflag=>1, ilog_type=> 'Delete', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 8)  --update price list status
	THEN		
		UPDATE item_master
			SET price_list = CASE WHEN price_list = false THEN true ELSE false END,
				modified_on = NOW()
			WHERE item_id = iitem_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)  --update template
	THEN
		UPDATE item_master
			SET item_group_id = iitem_group_id, item_category = iitem_category, item_section = iitem_section,
				supplier_id = isupplier_id, sort_order = itax_id, batch_based = ibatch_based, 
				add_cooly = iadd_cooly, allow_sales = iallow_sales, allow_purchase = iallow_purchase, 
				allow_sales_return = iallow_sales_return, allow_negative_stock = iallow_negative_stock,
				item_retail_item = iitem_retail_item, add_freight = iadd_freight, price_list = iprice_list,
				batch_config = ibatch_config, allow_negative_so = iallow_negative_so, item_status = false,
				allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, inclusive_tax = iinclusive_tax,
				barcode_sticker = ibarcode_sticker, profit_type = iitem_ename, profit_roundoff = ishortage_qty
			WHERE item_id = iitem_id;
		DELETE FROM item_unit_rates WHERE item_id = iitem_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			 
	ELSIF (iflag = 10) --duplicate item name
	THEN
		OPEN icursor FOR
		--SELECT 1 FROM item_master WHERE regexp_replace(lower(item_ename), '[^a-zA-Z0-9]', '', 'g') = regexp_replace(lower(iitem_ename), '[^a-zA-Z0-9]', '', 'g') AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		SELECT 1 FROM item_master WHERE lower(item_ename) = lower(iitem_ename) AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 13)	--delete unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN
			DELETE FROM item_unit_rates WHERE item_id = iitem_id AND unit_id = iitem_comp_id;
			UPDATE item_unit_rates SET unit_slno = unit_slno - 1 WHERE item_id = iitem_id AND unit_slno > isupplier_id;
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT 2;
			RETURN NEXT icursor;
		END IF;

	ELSIF (iflag = 14)	--validate duplicate barcode
	THEN
		OPEN icursor FOR
		SELECT 1 FROM ean_codes WHERE lower(ean_code) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--bulk import
	THEN		
		iitem_group_id := (SELECT item_group_id FROM item_group_master WHERE item_group_name = (xpath('//item_group_name/text()', fieldXML))[1]::text);
		iitem_category := (SELECT category_id FROM item_categories WHERE category_name = (xpath('//item_brand_name/text()', fieldXML))[1]::text);
		iitem_section := (SELECT unit_id FROM units WHERE unit_desc = (xpath('//unit_of_measure/text()', fieldXML))[1]::text);
		itax_id := (SELECT tax_id FROM item_tax_master WHERE gst_rate = ((xpath('//tax_rate/text()', fieldXML))[i]::text)::numeric);
		

		IF (iitem_group_id is null) THEN
			INSERT INTO 
				item_group_master (item_group_name)
			VALUES 
				((xpath('//item_group_name/text()', fieldXML))[1]::text) RETURNING item_group_id INTO iitem_group_id;
		END IF;
		IF (iitem_category is null) THEN
			INSERT INTO 
				item_categories (category_name)
			VALUES 
				((xpath('//item_brand_name/text()', fieldXML))[1]::text) RETURNING category_id INTO iitem_category;
		END IF;
		IF (iitem_section is null) THEN
			INSERT INTO 
				units (unit_desc, decimal_count)
			VALUES 
				((xpath('//unit_of_measure/text()', fieldXML))[1]::text, 4) RETURNING unit_id INTO iitem_section;
		END IF;
		IF (itax_id is null) THEN
			SELECT COALESCE(max(tax_id),0)+1 INTO itax_id FROM item_tax_master;
			INSERT INTO 
				item_tax_master (tax_id, tax_name, gst_rate)
			VALUES 
				(itax_id, CONCAT('GST ', (xpath('//tax_rate/text()', fieldXML))[1]::text, '%'), ((xpath('//tax_rate/text()', fieldXML))[i]::text)::numeric) RETURNING tax_id INTO itax_id;
		END IF;
			
		INSERT INTO
			item_master
			(item_comp_id, item_code, item_ename, item_tname, item_group_id, tax_id, item_com_code, item_category, batch_config)
		VALUES
			(0, (xpath('//item_code/text()', fieldXML))[1]::text, (xpath('//item_ename/text()', fieldXML))[1]::text,
			(xpath('//item_tname/text()', fieldXML))[1]::text, iitem_group_id, itax_id, 
			(xpath('//hsn_code/text()', fieldXML))[1]::text, iitem_category, 0) RETURNING item_id INTO iitem_id;	

		INSERT INTO
			item_unit_rates 
			(item_id, item_unit, cost_rate, ws_rate, ret_rate, bulk_rate, mrp_rate, min_rate, child_conversion, godown_id, unit_slno)
		VALUES
			(iitem_id, iitem_section, ((xpath('//purchase_rate/text()', fieldXML))[i]::text)::numeric, ((xpath('//selling_rate/text()', fieldXML))[i]::text)::numeric,
			((xpath('//selling_rate1/text()', fieldXML))[i]::text)::numeric, ((xpath('//selling_rate2/text()', fieldXML))[i]::text)::numeric,
			((xpath('//mrp_rate/text()', fieldXML))[i]::text)::numeric, ((xpath('//min_rate/text()', fieldXML))[i]::text)::numeric, 
			((xpath('//conversion_qty/text()', fieldXML))[i]::text)::numeric, 1, 0);

		IF ((xpath('//barcode/text()', fieldXML))[1]::text != '') THEN
			INSERT INTO
				ean_codes(item_id, ean_code, item_unit)
			VALUES
				(iitem_id, (xpath('//barcode/text()', fieldXML))[1]::text, iitem_section);
		END IF;

		IF (((xpath('//stock/text()', fieldXML))[1]::text)::numeric != 0) THEN
			INSERT INTO
				stocks
				(godown, item_id, unit_id, stock, ws_rate, ret_rate, bulk_rate, cost_rate, mrp_rate, batch_no, expiry_date, 
				min_rate, recd_stock, comp_id)
			VALUES
				(1, iitem_id, iitem_section, 
				((xpath('//stock/text()', fieldXML))[1]::text)::numeric, ((xpath('//selling_rate/text()', fieldXML))[1]::text)::numeric, 
				((xpath('//selling_rate1/text()', fieldXML))[1]::text)::numeric, ((xpath('//selling_rate2/text()', fieldXML))[1]::text)::numeric, 
				((xpath('//purchase_rate/text()', fieldXML))[1]::text)::numeric, ((xpath('//mrp_rate/text()', fieldXML))[1]::text)::numeric, 
				(xpath('//batch_no/text()', fieldXML))[1]::text, 
				CASE WHEN (xpath('//expiry_date/text()', fieldXML))[1]::text   = 'NULL' THEN NULL ELSE ((xpath('//expiry_date/text()', fieldXML))[1]::text)::date END,
				((xpath('//min_rate/text()', fieldXML))[1]::text)::numeric, ((xpath('//stock/text()', fieldXML))[1]::text)::numeric, 1);
		END IF;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16) --template
	THEN
		OPEN icursor FOR
		SELECT 
			ITEM.*,
			(SELECT sup_name FROM suppliers WHERE sup_id=ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM item_group_master WHERE item_group_id=ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM item_categories WHERE category_id=ITEM.item_category) AS brand_name,
			(SELECT section_name FROM item_sections WHERE section_id=ITEM.item_section) AS section_name,
			(SELECT unit_desc FROM units WHERE unit_id=ITEM.sort_order) AS unit_desc
			FROM item_master ITEM
			WHERE ITEM.item_id = -1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--update unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN			
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT 2;
			RETURN NEXT icursor;					
		END IF;
		
	ELSIF (iflag = 18)	--get current stock
	THEN
		OPEN icursor FOR
		SELECT UNIT.unit_desc, SUM(STK.stock) AS stock
			FROM stocks STK
				 INNER JOIN units UNIT ON UNIT.unit_id = STK.unit_id
			WHERE STK.acc_year = iitem_code AND STK.item_id = iitem_id
			GROUP BY UNIT.unit_desc
			HAVING SUM(STK.stock) > 0
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--check duplicate search code
	THEN
		OPEN icursor FOR
		SELECT 1 FROM item_master WHERE lower(item_code) = lower(iitem_code) AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--company list
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys	WHERE (is_active = true OR comp_id = (SELECT 0 FROM configs WHERE conf_id = 65 AND conf_value = 'No')) ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --tax list
	THEN 		
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM item_tax_master WHERE status = true ORDER BY tax_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--save template
	THEN
		UPDATE public.configs SET conf_value = iitem_ename WHERE conf_id = 78;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23)	--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 78;
		RETURN NEXT icursor;		
		
	END IF;
		
END;
$BODY$;

DROP FUNCTION public.fpos_payments;

CREATE OR REPLACE FUNCTION public.fpos_payments(
	iflag integer,
	ipayment_no bigint DEFAULT NULL::bigint,
	ireference_no character varying DEFAULT NULL::character varying,
	ipayment_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilocation_code character varying DEFAULT NULL::character varying,
	iterminal_code character varying DEFAULT NULL::character varying,
	ipay_mode character varying DEFAULT NULL::character varying,
	itran_type character varying DEFAULT NULL::character varying,
	ipayment_to character varying DEFAULT NULL::character varying,
	ipayment_ledger bigint DEFAULT NULL::bigint,
	iamount numeric DEFAULT NULL::numeric,
	inarration character varying DEFAULT NULL::character varying,
	isupervisior character varying DEFAULT NULL::character varying,
	icashier character varying DEFAULT NULL::character varying,
	icreated_by character varying DEFAULT NULL::character varying,
	isession_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ipp_seq BIGINT;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.pos_payments WHERE pp_location_code=ilocation_code AND pp_terminal_code=iterminal_code AND pp_tran_type=itran_type AND pp_payment_no=ipayment_no)
		THEN
			SELECT COALESCE(max(pp_payment_no),0)+1 INTO ipayment_no
				FROM public.pos_payments
				WHERE pp_location_code=ilocation_code AND pp_terminal_code=iterminal_code AND pp_tran_type=itran_type;
				
			INSERT INTO public.pos_payments(
				pp_location_code, pp_terminal_code, pp_session, pp_payment_no, pp_tran_type,
				pp_reference_no, pp_status, pp_created_by, pp_created_on)
				VALUES (ilocation_code, iterminal_code, isession_id, ipayment_no, itran_type,
						ireference_no, true, icreated_by, NOW()) RETURNING pp_seq INTO ipp_seq;
				
			INSERT INTO public.pos_payment_detail(
				payment_no, reference_no, payment_date, location_code, terminal_code, pay_mode, tran_type,
				payment_to, payment_ledger, amount, narration, supervisior, cashier, created_by, created_on,
				payment_seq, status, session_id)
				VALUES (ipayment_no, ireference_no, ipayment_date, ilocation_code, iterminal_code,
						ipay_mode, itran_type, ipayment_to, ipayment_ledger, iamount, inarration,
						isupervisior, icashier, icreated_by, NOW(), ipp_seq, true, isession_id);
		END IF;
		
		OPEN icursor FOR 
		SELECT ipp_seq AS payment_no;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT PPD.*, EXPL.ledger_ename
			FROM public.pos_payment_detail PPD
				 INNER JOIN public.acc_ledgers EXPL ON EXPL.ledger_code = PPD.payment_ledger
			WHERE PPD.payment_no=ipayment_no AND PPD.terminal_code=iterminal_code AND PPD.tran_type=itran_type;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.pos_payment_detail SET status=false WHERE payment_seq=ipayment_no;
		UPDATE public.pos_payments SET pp_status=false WHERE pp_seq=ipayment_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 4)	--select payment types
	THEN
		OPEN icursor FOR
		SELECT payment_desc FROM public.pos_payment_type WHERE tran_type = 'Payments' ORDER BY payment_desc;
		RETURN NEXT icursor;
				
	END IF;
END;
$BODY$;

DROP FUNCTION public.fpos_sessions;

CREATE OR REPLACE FUNCTION public.fpos_sessions(
	iflag integer,
	isession_id bigint DEFAULT NULL::integer,
	isession_no bigint DEFAULT NULL::integer,
	isession_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilocation_code character varying DEFAULT NULL::character varying,
	icounter_code character varying DEFAULT NULL::character varying,
	ifloat_amount numeric DEFAULT NULL::numeric,
	icreated_by character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml    XML;

BEGIN
	IF (iflag = 1) --new session
	THEN
		isession_no := (SELECT coalesce(max(session_no), 0)+1 FROM public.pos_sessions WHERE session_date::date = isession_date::date AND counter_code = icounter_code);
		
		INSERT INTO public.pos_sessions(
			location_code, counter_code, session_no, session_date, start_date, float_amount, status,
			created_by, created_on)
			VALUES (ilocation_code, icounter_code, isession_no, isession_date, isession_date,
				   ifloat_amount, true, icreated_by, NOW()) RETURNING session_id INTO isession_id;
				   
		OPEN icursor FOR 
		SELECT isession_id AS session_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select session detail
	THEN
		OPEN icursor FOR
		SELECT PS.counter_code, PS.session_id, PS.session_no, PS.session_date, PS.end_date,
			   PS.float_amount, PS.print_count, PS.closing_amount, SR.sr_amount, SR.return_cash, PAY.pay_amount, PAY.rec_amount,
			   SAL.total_sales, SAL.refund_amt, SAL.min_billno, SAL.max_billno, SAL.total_bills, SAL.cash_discount,
			   (coalesce(TENDER.totalcash_tender,0) - coalesce(SAL.refund_amt,0)) AS cash_sales,
			   (coalesce(PS.float_amount,0) + (coalesce(TENDER.totalcash_tender,0) - coalesce(SAL.refund_amt,0)) -  coalesce(SR.return_cash,0) - coalesce(PAY.pay_amount,0) + coalesce(PAY.rec_amount,0)) AS cash_total
			FROM public.pos_sessions PS
				 LEFT JOIN LATERAL (
					 SELECT SUM(bill_amt) AS total_sales, SUM(refund_amt) AS refund_amt, MIN(sale_no) AS min_billno,
					 		MAX(sale_no) AS max_billno, COUNT(*) AS total_bills, SUM(cash_disc_amt) AS cash_discount
			 			FROM public.sales
						WHERE acc_year = iacc_year AND status = true AND session_id = isession_id
				 ) SAL ON true
				 LEFT JOIN LATERAL (
					SELECT SUM(sr_amount) AS sr_amount, SUM(CASE WHEN adjustment_type = 'Return Cash' THEN sr_amount ELSE 0 END) AS return_cash
					 FROM public.sales_return
						WHERE acc_year = iacc_year AND status = true AND session_id = isession_id
				) SR ON true
				LEFT JOIN LATERAL (
					SELECT sum(case when tran_type = 'Payments' then amount else 0 end) AS pay_amount,
					 	   sum(case when tran_type = 'Receipts' then amount else 0 end) AS rec_amount
					 FROM public.pos_payment_detail
						WHERE status = true AND session_id = isession_id
				)PAY ON true
				LEFT JOIN LATERAL (
					SELECT SUM(tender_amount) AS totalcash_tender
						FROM public.acc_tender_detail
						WHERE acc_year = iacc_year AND session_id = isession_id AND voucher_code = 5 AND tender_type = 1 AND status = true
				)TENDER ON true				
			WHERE PS.session_id = isession_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	-- tender detail
	THEN
		OPEN icursor FOR
		SELECT ATD.tender_id, TM.tender_type, TM.tender_name, COUNT(ATD.*) AS tcount, SUM(ATD.tender_amount) AS total_tender
			FROM public.acc_tender_detail ATD
				 INNER JOIN public.tender_master TM ON TM.tender_id = ATD.tender_id
			WHERE ATD.acc_year = iacc_year AND ATD.status = true AND ATD.session_id = isession_id AND ATD.voucher_code = 5
			GROUP BY ATD.tender_id, TM.tender_type, TM.tender_name;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--close session
	THEN
		UPDATE public.pos_sessions
			SET end_date = isession_date, closing_amount = ifloat_amount, print_count = print_count+1,
				modified_on = NOW(), modified_by = icreated_by, status = false
			WHERE session_id = isession_id;
		DELETE FROM public.pos_session_denomination WHERE session_id = isession_id;
		
		FOREACH ixml in array xpath('//DenomList', XMLPARSE(CONTENT idenom_xml))
		LOOP
			INSERT INTO public.pos_session_denomination(
				session_id, session_no, location_code, counter_code, pay_mode, denom_name, denom_count, denom_amount, status)
				VALUES (isession_id, isession_no, ilocation_code, icounter_code,
						'Cash', (xpath('//denom_name/text()', ixml))[1],
						((xpath('//denom_count/text()', ixml))[1]::text)::numeric,
						((xpath('//denom_amount/text()', ixml))[1]::text)::numeric, true);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select denomination list
	THEN
		OPEN icursor FOR
		SELECT denom_name, denom_count, denom_amount FROM public.pos_session_denomination WHERE session_id = isession_id AND status = true ORDER BY denom_name::numeric DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select payment list
	THEN
		OPEN icursor FOR
		SELECT PPD.payment_no, PL.ledger_ename, PPD.amount, PPD.narration
			FROM public.pos_payment_detail PPD
				 INNER JOIN public.acc_ledgers PL ON PL.ledger_code = PPD.payment_ledger
			WHERE PPD.session_id = isession_id AND PPD.status = true AND tran_type = 'Payments'
			ORDER BY PPD.payment_no ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--print sales refund bills
	THEN
		OPEN icursor FOR
		SELECT sale_refno, items_count, sr_amount, other_charge
			FROM public.sales_return
			WHERE acc_year = iacc_year AND session_id = isession_id AND status = true
			ORDER BY sr_date ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--print sales refund bill detail
	THEN
		OPEN icursor FOR
		SELECT SR.sale_refno, ITM.item_ename, SUM(SRD.item_qty) AS return_qty, SRD.net_amount
			FROM public.sale_return_details SRD
				 inner join public.sales_return SR ON SR.voucher_no = SRD.voucher_no
				 inner join public.item_master ITM ON ITM.item_id = SRD.item_id
			WHERE SR.acc_year = iacc_year AND SR.session_id = isession_id AND SR.status = true
			GROUP BY SRD.item_slno, SR.sale_refno, SRD.net_amount, ITM.item_ename, SR.sr_date
			ORDER BY SR.sr_date ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--print card detail
	THEN
		OPEN icursor FOR
		SELECT voucher_refno, card_no, (tender_amount-surcharge_amount) AS tender_amount, surcharge_amount
			FROM public.acc_tender_detail
			WHERE acc_year = iacc_year AND status = true AND session_id = isession_id AND tender_type = 3 AND voucher_code = 5
			ORDER BY voucher_no ASC;
		RETURN NEXT icursor;
	
	END IF;
END;
$BODY$;



DROP FUNCTION attendance.fattendance_report;

CREATE OR REPLACE FUNCTION attendance.fattendance_report(
	iflag integer,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	iemployee_id integer DEFAULT NULL::integer,
	idepartment_id integer DEFAULT NULL::integer,
	idesignation_id integer DEFAULT NULL::integer,
	istatus character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1)	--daily attendance report
	THEN
		OPEN icursor FOR
		SELECT
			EMP.emp_id, EMP.emp_name, DEPT.group_name, DESIG.designation_name, SERIAL_DATE::date,
			string_agg(concat(to_char(EPUNCH.log_date, 'HH:MI AM'), CASE WHEN EPUNCH.is_manual THEN concat(' (',EPUNCH.remarks,')') END), ', ' ORDER BY EPUNCH.log_date) as punches,
			CASE
				WHEN LEAVE.leave_type is not null THEN concat('Leave (', LEAVE.leave_type, ')')
				WHEN WOFF.woff_type is not null THEN concat('Weekly Off (', WOFF.woff_type, ')')
				WHEN EPUNCH.log_date::date = SERIAL_DATE::date THEN 'Present'
				ELSE 'Absent'
			END AS status,
			concat(LEAVE.remarks, WOFF.remarks, CASE WHEN OD.remarks is not null THEN concat('Permission: ', date_part('EPOCH', (OD.to_time-OD.from_time)::time)/60, ' Mins (', OD.remarks, ')') END) AS remarks
			FROM
				public.employee_master EMP
				INNER JOIN public.acc_groups DEPT ON DEPT.group_id=EMP.department_id
				LEFT JOIN public.employee_designations DESIG ON DESIG.designation_id=EMP.designation_id
				INNER JOIN generate_series(ifrom_date, ito_date, interval '1 day') AS SERIAL_DATE ON true
				LEFT JOIN attendance.employee_logs EPUNCH ON EPUNCH.employee_id=EMP.emp_id AND EPUNCH.log_date::date=SERIAL_DATE::date
				LEFT JOIN attendance.employee_leaves LEAVE ON SERIAL_DATE::date BETWEEN LEAVE.from_date AND LEAVE.to_date AND LEAVE.employee_id=EMP.emp_id AND LEAVE.status=true AND LEAVE.is_approved=true
				LEFT JOIN attendance.weekly_offs WOFF ON WOFF.employee_id=EMP.emp_id AND WOFF.woff_date=SERIAL_DATE::date AND WOFF.status=true AND WOFF.is_approved=true
				LEFT JOIN attendance.outdoor_entries OD ON OD.employee_id=EMP.emp_id AND SERIAL_DATE::date BETWEEN OD.from_date AND OD.to_date AND OD.status=true AND OD.is_approved=true
			WHERE
				EMP.status=true AND
				CASE WHEN idesignation_id != 0 THEN EMP.designation_id = idesignation_id ELSE EMP.status=true END AND
				CASE WHEN idepartment_id != 0 THEN EMP.department_id = idepartment_id ELSE EMP.status=true END
			GROUP BY
				EMP.emp_id, EMP.emp_name, EMP.status, DEPT.group_name, DESIG.designation_name, SERIAL_DATE::date, EPUNCH.log_date::date,
				LEAVE.leave_type, WOFF.woff_type, LEAVE.remarks, WOFF.remarks, OD.from_time, OD.to_time, OD.remarks
			HAVING
				CASE
					WHEN istatus='Only Present' THEN EPUNCH.log_date::date is not null
					WHEN istatus='Only Absent' THEN EPUNCH.log_date::date is null
					ELSE EMP.status=true
				END
			ORDER BY
				EMP.emp_name, SERIAL_DATE::date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--monthly attendance
	THEN
		DROP TABLE attendance.mytable;
		CREATE TABLE attendance.mytable AS
		SELECT
			emp_id, emp_name, serial_date, worked_hours, punches, woff_count,
			(CASE WHEN status != 'Holiday' THEN working_hours ELSE '00:00:00' END) AS working_hours,
			(shift_late - grace_mins) AS shift_late,
			(early_going - grace_mins) AS early_going,
			(break_late - grace_mins) AS break_late,
			CASE WHEN status IN ('Present', 'Half Day') AND (woff_type is null) AND (leave_type is null) THEN date_part('EPOCH', (worked_hours::time/60) - (working_hours::time/60)) ELSE 0 END AS ot_hours,
			
			concat
			(
				CASE WHEN (shift_late - grace_mins) >= 1 THEN concat('Mrng Late: ', shift_late::integer::text, ' Mins, ') END,
				CASE WHEN (early_going - grace_mins) >= 1 THEN concat('Early Going: ',early_going::integer::text, ' Mins, ') END,
				CASE WHEN (break_late - grace_mins) >= 1 THEN concat('Lunch Late: ', break_late::integer::text, ' Mins, ') END,
				CASE WHEN od_remarks != '' THEN concat(od_remarks,', ') END,
				CASE WHEN leave_remarks != '' THEN concat(leave_remarks,', ') END,
				CASE WHEN woff_remarks != '' THEN concat(woff_remarks,', ') END,
				CASE WHEN holiday_name != '' THEN concat(holiday_name,', ') END,
				CASE WHEN status IN ('Absent', 'Half Day') AND (woff_type is null) AND (leave_remarks is null) AND worked_hours != '00:00:00' THEN 'Worked Hrs < Min Hrs ' END
			) AS remarks,
			CASE
				WHEN status = 'Absent' AND leave_type = 'Full Day' THEN concat(status, '(a)')
				WHEN status = 'Absent' AND leave_type = 'Half Day' THEN concat('Half Day', '(a)')
				WHEN status = 'Half Day' AND leave_type = 'Half Day' THEN concat(status, '(a)')
				WHEN status = 'Absent' AND woff_type = 'Full Day' THEN concat(status, '(w)')
				WHEN status = 'Absent' AND woff_type = 'Half Day' THEN concat('Half Day', '(w)')
				WHEN status = 'Half Day' AND woff_type = 'Half Day' THEN concat(status, '(w)')				
				WHEN status = 'Absent' AND leave_type is null AND leave_type is null THEN concat(status, '(A)')
				WHEN status = 'Half Day' AND leave_type is null AND leave_type is null THEN concat(status, '(A)')
				ELSE status
			END AS status
				
			FROM (
				SELECT
					EMP.emp_id, EMP.emp_name, DEPT.group_name, DESIG.designation_name, SERIAL_DATE::date,
					EPUNCH.punches, SHIFT.grace_mins, LEAVE.remarks AS leave_remarks, WOFF.remarks AS woff_remarks,
					HOLIDAY.holiday_name, WOFF.woff_type, LEAVE.leave_type, SHIFT.woff_count,
					CASE WHEN OD.remarks IS NOT NULL THEN concat('Permission: ', date_part('EPOCH', (OD.to_time - OD.from_time)::time)/60, ' Mins (', OD.remarks, ')') END AS od_remarks,
				
					CASE WHEN (WOFF.woff_type = 'Half Day' OR LEAVE.leave_type = 'Half Day')
						 THEN (CASE WHEN EPUNCH.log_date[1]::time < (SHIFT.shift_begintime + interval '1 hour')::time
							   THEN date_part('EPOCH', EPUNCH.log_date[1]::time - SHIFT.shift_begintime) / 60
							   ELSE 0 END)
				
						 WHEN (EPUNCH.log_date[1]::time NOT BETWEEN coalesce(OD.from_time, SHIFT.shift_begintime) AND coalesce(OD.to_time, SHIFT.shift_begintime))
						 THEN date_part('EPOCH', EPUNCH.log_date[1]::time - SHIFT.shift_begintime) / 60
						 ELSE 0 END AS shift_late,
				
					CASE WHEN SHIFT.enable_break1 = true AND CNSTRAINT.late_arrival_break AND EPUNCH.log_date[3]::time NOT BETWEEN coalesce(OD.from_time, SHIFT.shift_endtime) AND coalesce(OD.to_time, SHIFT.shift_endtime) THEN date_part('EPOCH', EPUNCH.log_date[3]::time - (EPUNCH.log_date[1]::time + (EPUNCH.log_date[2] - EPUNCH.log_date[1]) + (SHIFT.break1_endtime - SHIFT.break1_begintime))::time) / 60 ELSE 0 END AS break_late,
				
					CASE WHEN (EPUNCH.log_date[4]::time NOT BETWEEN coalesce(OD.from_time, SHIFT.shift_endtime) AND coalesce(OD.to_time, SHIFT.shift_endtime)) THEN date_part('EPOCH', SHIFT.shift_endtime - EPUNCH.log_date[4]::time) / 60 ELSE 0  END AS early_going,
				
					(SHIFT.shift_endtime - SHIFT.shift_begintime)::time - CASE WHEN SHIFT.enable_break1 = true THEN (SHIFT.break1_endtime - SHIFT.break1_begintime)::time ELSE '00:00:00'::time END AS working_hours,
					((coalesce(EPUNCH.log_date[2]::time, CASE WHEN EPUNCH.log_date[1] IS NOT NULL THEN EPUNCH.log_date[1]::time ELSE SHIFT.shift_begintime END) - coalesce(EPUNCH.log_date[1]::time, SHIFT.shift_begintime))
			 		+ (coalesce(EPUNCH.log_date[4]::time, '00:00:00') - coalesce(EPUNCH.log_date[3]::time, '00:00:00'))
			 		+ (coalesce(EPUNCH.log_date[6]::time, '00:00:00') - coalesce(EPUNCH.log_date[5]::time, '00:00:00'))
			 		+ (coalesce(OD.to_time::time, '00:00:00') - coalesce(OD.from_time::time, '00:00:00')))::time AS worked_hours,
				
					CASE WHEN HOLIDAY.holiday_id IS NOT NULL THEN 'Holiday'
						 WHEN left(SHIFT.weekly_off, 3) = to_char(SERIAL_DATE::date, 'Dy') THEN 'Absent(w)'
						 WHEN (coalesce(EPUNCH.log_date[2]::time, CASE WHEN EPUNCH.log_date[1] IS NOT NULL THEN EPUNCH.log_date[1]::time ELSE SHIFT.shift_begintime END) - coalesce(EPUNCH.log_date[1]::time, SHIFT.shift_begintime) + (coalesce(EPUNCH.log_date[4]::time, '00:00:00') - coalesce(EPUNCH.log_date[3]::time, '00:00:00')) + (coalesce(EPUNCH.log_date[6]::time, '00:00:00') - coalesce(EPUNCH.log_date[5]::time, '00:00:00')) + coalesce((OD.to_time - OD.from_time)::time, '00:00:00'))::time >= CNSTRAINT.absent_halfday THEN 'Present'
						 WHEN (coalesce(EPUNCH.log_date[2]::time, CASE WHEN EPUNCH.log_date[1] IS NOT NULL THEN EPUNCH.log_date[1]::time ELSE SHIFT.shift_begintime END) - coalesce(EPUNCH.log_date[1]::time, SHIFT.shift_begintime) + (coalesce(EPUNCH.log_date[4]::time, '00:00:00') - coalesce(EPUNCH.log_date[3]::time, '00:00:00')) + (coalesce(EPUNCH.log_date[6]::time, '00:00:00') - coalesce(EPUNCH.log_date[5]::time, '00:00:00')) + coalesce((OD.to_time - OD.from_time)::time, '00:00:00'))::time BETWEEN CNSTRAINT.absent_fullday AND CNSTRAINT.absent_halfday THEN 'Half Day'
						 ELSE 'Absent' END AS status
					FROM
						public.employee_master EMP
						INNER JOIN public.acc_groups DEPT ON DEPT.group_id = EMP.department_id
						INNER JOIN attendance.employee_constraints CNSTRAINT ON CNSTRAINT.constraint_id = EMP.att_constraint
						INNER JOIN attendance.employee_shifts SHIFT ON SHIFT.shift_id = EMP.att_shift
						LEFT JOIN public.employee_designations DESIG ON DESIG.designation_id = EMP.designation_id
						INNER JOIN generate_series(ifrom_date, ito_date, interval '1 day') AS SERIAL_DATE ON true
						LEFT JOIN LATERAL (
							SELECT employee_id, woff_date, woff_type, remarks
								FROM attendance.weekly_offs
								WHERE woff_date::date BETWEEN ifrom_date AND ito_date AND status = true AND is_approved = true
						) WOFF ON WOFF.employee_id = EMP.emp_id AND WOFF.woff_date = SERIAL_DATE::date
						LEFT JOIN attendance.employee_leaves LEAVE ON SERIAL_DATE::date BETWEEN LEAVE.from_date AND LEAVE.to_date AND LEAVE.employee_id = EMP.emp_id AND LEAVE.status = true AND LEAVE.is_approved = true					
						LEFT JOIN attendance.outdoor_entries OD ON OD.employee_id = EMP.emp_id AND SERIAL_DATE::date BETWEEN OD.from_date AND OD.to_date AND OD.status = true AND OD.is_approved = true
						LEFT JOIN LATERAL (
							SELECT holiday_id, holiday_date, holiday_name
								FROM attendance.holidays
								WHERE holiday_date::date BETWEEN ifrom_date AND ito_date AND status = true								
						) HOLIDAY ON HOLIDAY.holiday_date = SERIAL_DATE::date
						LEFT JOIN LATERAL (
							SELECT
								employee_id, array_agg(log_date ORDER BY log_date) AS log_date, log_date::date AS log_sdate,
								string_agg(concat(to_char(log_date, 'HH:MI AM'), CASE WHEN is_manual = true THEN concat(' (',remarks,')') END), ', ' ORDER BY log_date) as punches
								FROM attendance.employee_logs
								WHERE status = true AND log_date::date BETWEEN ifrom_date AND ito_date
								GROUP BY employee_id, log_date::date
						) EPUNCH ON EPUNCH.employee_id = EMP.emp_id AND EPUNCH.log_sdate = SERIAL_DATE::date
					WHERE
						EMP.status = true AND
						CASE WHEN idepartment_id > 0 THEN EMP.department_id = idepartment_id ELSE EMP.status = TRUE END AND
						CASE WHEN iemployee_id > 0 THEN EMP.emp_id = iemployee_id ELSE EMP.status = TRUE END
					ORDER BY
						EMP.emp_name, SERIAL_DATE::date) monthlyattendance;
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag=3) --select abstract
	THEN
		OPEN icursor FOR
		SELECT
			to_char(SUM(working_hours), 'HH24:MI') AS working_hrs,
			to_char(SUM(worked_hours) , 'HH24:MI') AS worked_hrs,
			COUNT(*) - woff_count AS working_days,
			SUM(CASE WHEN status IN ('Present', 'Absent(w)') THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)', 'Half Day(w)') THEN 0.5 ELSE 0 END) AS worked_days,
	 		SUM(CASE WHEN (shift_late > 1 AND break_late > 1) THEN 2 WHEN (shift_late > 1 OR break_late > 1) THEN 1 ELSE 0 END) AS late_comings,
	 		SUM(CASE WHEN early_going > 1 THEN 1 ELSE 0 END) AS early_going,
	 		SUM(CASE WHEN status = 'Absent(a)' OR status = 'Absent(A)' THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)') THEN 0.5 ELSE 0 END) AS absent_days,
	 		SUM(CASE WHEN status = 'Absent(A)' THEN 1 WHEN status = 'Half Day(A)' THEN 0.5 ELSE 0 END) AS leaves,
			SUM(CASE WHEN status = 'Absent(w)' THEN 1 WHEN status = 'Half Day(w)' THEN 0.5 ELSE 0 END) AS woff_count
			FROM
				attendance.mytable
			GROUP BY
				woff_count;
		RETURN NEXT icursor;	
		
ELSIF (iflag=3) --select abstract
	THEN
		OPEN icursor FOR
		SELECT
			to_char(SUM(working_hours), 'HH24:MI') AS working_hrs,
			to_char(SUM(worked_hours) , 'HH24:MI') AS worked_hrs,
			COUNT(*) - woff_count AS working_days,
			SUM(CASE WHEN status IN ('Present', 'Absent(w)') THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)', 'Half Day(w)') THEN 0.5 ELSE 0 END) AS worked_days,
	 		SUM(CASE WHEN (shift_late > 1 AND break_late > 1) THEN 2 WHEN (shift_late > 1 OR break_late > 1) THEN 1 ELSE 0 END) AS late_comings,
	 		SUM(CASE WHEN early_going > 1 THEN 1 ELSE 0 END) AS early_going,
	 		SUM(CASE WHEN status = 'Absent(a)' OR status = 'Absent(A)' THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)') THEN 0.5 ELSE 0 END) AS absent_days,
	 		SUM(CASE WHEN status = 'Absent(A)' THEN 1 WHEN status = 'Half Day(A)' THEN 0.5 ELSE 0 END) AS leaves,
			SUM(CASE WHEN status = 'Absent(w)' THEN 1 WHEN status = 'Half Day(w)' THEN 0.5 ELSE 0 END) AS woff_count
			FROM
				attendance.mytable
			GROUP BY
				woff_count;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 4)	--daily attendance abstract
	THEN
		OPEN icursor FOR
		SELECT
			SUM(CASE WHEN status IN ('Present', 'Absent(w)') THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)', 'Half Day(w)') THEN 0.5 ELSE 0 END) AS worked_days,
	 		SUM(CASE WHEN (shift_late > 1 AND break_late > 1) THEN 2 WHEN (shift_late > 1 OR break_late > 1) THEN 1 ELSE 0 END) AS late_comings,
	 		SUM(CASE WHEN early_going > 1 THEN 1 ELSE 0 END) AS early_going,
	 		SUM(CASE WHEN status = 'Absent(a)' OR status = 'Absent(A)' THEN 1 WHEN status IN ('Half Day(a)', 'Half Day(A)') THEN 0.5 ELSE 0 END) AS absent_days,
	 		SUM(CASE WHEN status = 'Absent(A)' THEN 1 WHEN status = 'Half Day(A)' THEN 0.5 ELSE 0 END) AS leaves,
			SUM(CASE WHEN status = 'Absent(w)' THEN 1 WHEN status = 'Half Day(w)' THEN 0.5 ELSE 0 END) AS woff_count
			FROM
				attendance.mytable;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;


