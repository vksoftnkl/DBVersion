#include "mainwindow.h"
#include "ui_mainwindow.h"

#include <simplecrypt.h>
#include <settingmanager.h>
#include <IniConstants.h>
#include <copyexe.h>

#include <QSqlQuery>
#include <QMessageBox>
#include <QSqlError>
#include <QDateTime>
#include <QTextStream>
#include <QDebug>
#include <QTextCodec>

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
    , ui(new Ui::MainWindow)
{
    ui->setupUi(this);
    centralWidget()->setLayout(ui->GLMainLayout);

    ui->tableWidget->setColumnWidth(0, 100);
    ui->tableWidget->setColumnWidth(1, 100);
    ui->tableWidget->setColumnWidth(2, 300);
    ui->tableWidget->setColumnWidth(3, 150);
    ui->tableWidget->setColumnWidth(4, 100);
    ui->tableWidget->setItemDelegate(new DBVersionDelegate(this));


    SimpleCrypt crypto(Q_UINT64_C(0x092ac4a5acb7f223));
    QStringList connString = crypto.decryptToString(SettingMgr.read(DBConstants.ConnectionString).toString()).split(';');


    ui->textEdit->setWindowTitle("Sql Script");
    ui->textEdit->setParent(this, Qt::Dialog);
    ui->textEdit->setWindowModality(Qt::ApplicationModal);
}

MainWindow::~MainWindow()
{
    delete ui;
}

void MainWindow::on_pBPopulate_clicked()
{
    QSqlDatabase db = QSqlDatabase::addDatabase("QPSQL");
    db.setDatabaseName(ui->lEDBName->text());
    db.setPassword("vksoftwares2407");
    db.setUserName(ui->lEUserName->text());
    db.setHostName(ui->lEHostName->text());
    db.setPort(ui->lEPortNo->text().toInt());

    if (! db.open()) {
        QMessageBox::warning(NULL, "Connection Error", db.lastError().text());
        return;
    }

    ui->tableWidget->setRowCount(0);
    this->insertVersion("1.1", "18-10-2222", "Bugs Fixed");
    this->insertVersion("1.2", "20-10-2222", "Bugs Fixed");
    this->insertVersion("1.3", "29-10-2022", "TCS Updated");
    this->insertVersion("1.4", "04-11-2022", "Bill Duplicating feature added");
    this->insertVersion("1.5", "18-12-2022", "Loyalty Scheme Changes");
    this->insertVersion("1.6", "25-11-2022", "Tmp.Customer Name");
    this->insertVersion("1.7", "03-12-2022", "Bug Fixes");
    this->insertVersion("1.8", "13-12-2022", "Compliment Scheme");
    this->insertVersion("1.9", "20-12-2022", "All Company feature added");
    this->insertVersion("2.0", "30-12-2022", "Bug Fixes");
    this->insertVersion("2.1", "07-01-2023", "Bug Fixes");
    this->insertVersion("2.2", "19-01-2023", "Sales Agent & Commision");
    this->insertVersion("2.3", "30-01-2023", "Auto Brake stock, TDS in Receipt & Payment");
    this->insertVersion("2.4", "16-02-2023", "Voucher Tax Log Generation");
    this->insertVersion("2.5", "25-02-2023", "Letter Pad");
    this->insertVersion("2.6", "28-03-2023", "Fiscal Year Table Partition");
    this->insertVersion("2.7", "15-04-2023", "Bugs Fixed");
    this->insertVersion("2.8", "01-07-2023", "Gate Inward");
    this->insertVersion("2.9", "24-08-2023", "Bugs Fixed");
    this->insertVersion("2.10", "05-09-2023", "Dispatch Detail");
    this->insertVersion("2.11", "20-09-2023", "GSTR1 Updation");
    this->insertVersion("2.12", "23-09-2023", "Bug Fixes");
    this->insertVersion("2.13", "18-11-2023", "Bug Fixes");
    this->insertVersion("2.14", "04-12-2023", "Bug Fixes");
    this->insertVersion("2.15", "18-12-2023", "Bug Fixes");
    this->insertVersion("2.16", "29-12-2023", "Hold Purchase Invoice");
    this->insertVersion("2.17", "23-01-2024", "Whatsapp Feature");
    this->insertVersion("2.18", "23-02-2024", "Collection Approval");
    this->insertVersion("2.19", "05-03-2024", "Prescription");
    this->insertVersion("2.20", "16-03-2024", "Branch Maintenance");
    this->insertVersion("2.21", "23-03-2024", "Branch Outward & Inward");
    this->insertVersion("2.22", "13-04-2024", "Bug Fixes");
    this->insertVersion("3.0", "01-05-2024", "Fiscal Year Attach/Detach");
    this->insertVersion("3.1", "01-08-2024", "Additional features");
    this->insertVersion("3.2", "04-12-2024", "Added few breaks for attendance");
    this->insertVersion("3.3", "04-12-2024", "Cashier management");
    this->insertVersion("3.4", "11-01-2025", "Sales Agent and loyalty schemes");
    this->insertVersion("3.5", "18-02-2025", "Sales Mobile App Integration");
    this->insertVersion("3.6", "26-02-2025", "Reorder Advanced");
    this->insertVersion("3.7", "18-04-2025", "Pepsico Data Import");
    this->insertVersion("3.8", "09-05-2025", "Bill Delivery Update");
    this->insertVersion("3.9", "01-06-2025", "Whatsapp Integration");
    this->insertVersion("3.10", "21-06-2025", "GSTR1 & Hsn Master");
    this->insertVersion("3.11", "24-06-2025", "Mobile Collection By Tender wise");
    this->insertVersion("3.12", "02-07-2025", "HSN wise detail");
    this->insertVersion("3.13", "26-07-2025", "Print Group Additions");
    this->insertVersion("3.14", "28-07-2025", "Supplier Payment - Tender wise");
    this->insertVersion("3.15", "01-08-2025", "Tax Ledgers & Acc Groups Update");
    this->insertVersion("3.16", "05-08-2025", "Sales Tax Ledgers Update");
    this->insertVersion("3.17", "15-08-2025", "Sales return Tax Ledgers Update");
    this->insertVersion("3.18", "21-08-2025", "Purchase Tax Ledgers Update");
    this->insertVersion("3.19", "21-08-2025", "HSN Code Inclusion as Master");
    this->insertVersion("3.20", "04-09-2025", "Auto Posting Vouchers");
    this->insertVersion("3.21", "11-10-2025", "Dash Board");
    this->insertVersion("4.0", "28-10-2025", "Loyalty Redemption by Items");
    this->insertVersion("4.1", "04-11-2025", "Invoice No Formatting");
    this->insertVersion("4.2", "12-11-2025", "Change Selling Price");
    this->insertVersion("4.3", "27-11-2025", "(change selling price ctrl+f, change selling bulk, item entry uom table), price levels");
    this->insertVersion("4.4", "04-12-2025", "Godown Stock Dispatch");
    this->insertVersion("4.5", "08-12-2025", "Daybook Detail");
    this->insertVersion("4.6", "09-01-2026", "Hold Operations");
    this->insertVersion("4.7", "14-02-2026", "Windows Update");
    this->insertVersion("4.8", "16-04-2026", "Quotation - Copy");

    ui->tableWidget->resizeRowToContents(57);

    QSqlQuery query("SELECT * FROM public.version_update ORDER BY version_date, version_no");
    while (query.next()) {
        for (int row = 0; row < ui->tableWidget->rowCount(); ++row) {
            if (ui->tableWidget->model()->index(row, 0).data(0).toString() == query.value("version_no").toString()) {
                QDateTime updateTime(query.value("update_date").toDate(), query.value("update_time").toTime());
                ui->tableWidget->setItem(row, 3, new QTableWidgetItem(updateTime.toString("dd-MM-yy hh:mm AP")));
                ui->tableWidget->setItem(row, 4, new QTableWidgetItem(query.value("update_status").toString()));
            }
        }
    }
}

void MainWindow::insertVersion(QString vNo, QString vDate, QString desc)
{
    int row = ui->tableWidget->rowCount();
    ui->tableWidget->insertRow(ui->tableWidget->rowCount());
    ui->tableWidget->setItem(row, 0, new QTableWidgetItem(vNo));
    ui->tableWidget->setItem(row, 1, new QTableWidgetItem(vDate));
    ui->tableWidget->setItem(row, 2, new QTableWidgetItem(desc));
}

void MainWindow::readStdOut(int /*exitCode*/)
{
    QString ErrorString = process->readAllStandardError();

    if (ErrorString.isEmpty()) {
        QSqlQuery vQuery;
        vQuery.prepare("INSERT INTO public.version_update(version_no, version_date, version_desc, update_date, update_time, update_user, update_status) VALUES (:version_no, :version_date, :version_desc, :update_date, :update_time, :update_user, :update_status);");
        vQuery.bindValue(":version_no"   , ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 0).data(0).toString());
        vQuery.bindValue(":version_date" , QDate::fromString(ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 1).data(0).toString(),"dd-MM-yyyy").toString("yyyy/MM/dd"));
        vQuery.bindValue(":version_desc" , ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 2).data(0).toString());
        vQuery.bindValue(":update_date"  , QDate::currentDate().toString("yyyy/MM/dd"));
        vQuery.bindValue(":update_time"  , QTime::currentTime());
        vQuery.bindValue(":update_status", "Y");
        if (vQuery.exec()) {
            ui->tableWidget->setItem(ui->tableWidget->currentRow(), 4, new QTableWidgetItem("Y"));
            emit this->nextRow(ui->tableWidget->currentRow()+1);
        } else {
            QMessageBox::warning(NULL, "Insert Error", vQuery.lastError().text());
        }
    } else {
        QMessageBox::warning(NULL, "Sql Error", ErrorString);
    }
}

void MainWindow::updateSqlRow()
{
    QFile inFile(":/Sql/Sql/"+ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 0).data(0).toString()+".sql");
    if(!inFile.open(QFile::ReadOnly | QFile::Text)) {
        QMessageBox::warning(NULL, "Resource File Error", inFile.errorString());
        return;
    }
    QTextStream in(&inFile);
    QString queryStr(in.readAll());
    inFile.close();

    QFile outFile(QCoreApplication::applicationDirPath()+"/out.sql");
    if (!outFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
        QMessageBox::warning(NULL, "Output File Error", outFile.errorString());
        return;
    }
    QTextStream out(&outFile);
    out << queryStr;
    outFile.close();


    process = new QProcess(this);
    connect(process, SIGNAL(finished(int)), this, SLOT(readStdOut(int)));

    connect(process, static_cast<void(QProcess::*)(QProcess::ProcessError)>(&QProcess::error),
    [=](QProcess::ProcessError error){
        qDebug() << "error enum val = " << error << endl; });

    QStringList argList;    
    argList.append(QString("postgres://%1:%2@%3:%4/%5").arg(ui->lEUserName->text(), "vksoftwares2407", ui->lEHostName->text(), ui->lEPortNo->text(), ui->lEDBName->text()));
    argList.append("-1");
    argList.append("-f");
    argList.append(outFile.fileName());

    process->start("psql", argList);

    if (!process->waitForStarted()) {
        QMessageBox::warning(NULL, "QProcess Error", process->errorString());
        return;
    }

    if (!process->waitForFinished()) {
        QMessageBox::warning(NULL, "QProcess Error", process->errorString());
        return;
    }
}

void MainWindow::updateSqlWindows()
{
    QFile inFile(":/Sql/Sql/"+ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 0).data(0).toString()+".sql");
    if (!inFile.open(QFile::ReadOnly | QFile::Text)) {
        QMessageBox::warning(NULL, "Resource File Error", inFile.errorString());
        return;
    }
    QTextStream in(&inFile);
    QString queryStr(in.readAll());
    inFile.close();

    QFile outFile(QCoreApplication::applicationDirPath()+"/out.sql");
    if (!outFile.open(QIODevice::WriteOnly | QIODevice::Text)) {
        QMessageBox::warning(NULL, "Output File Error", outFile.errorString());
        return;
    }
    QTextStream out(&outFile);
    out << queryStr;
    outFile.close();

    QString psqlPath = "psql.exe";

    QStringList argList;
    argList << "-h" << ui->lEHostName->text();
    argList << "-U" << ui->lEUserName->text();
    argList << "-d" << ui->lEDBName->text();
    argList << "-p" << ui->lEPortNo->text();
    argList << "-1";
    argList << "-f" << outFile.fileName();

    process = new QProcess(this);
    connect(process,SIGNAL(finished(int)),this,SLOT(readStdOut(int)));


    // set password env var
    QStringList env = QProcess::systemEnvironment();
    env << "PGPASSWORD=" + QString("vksoftwares2407");
    process->setEnvironment(env);

    process->start(psqlPath, argList);

    if (!process->waitForStarted()) {
        QMessageBox::warning(NULL, "QProcess Error", process->errorString());
        return;
    }

    if (!process->waitForFinished()) {
        QMessageBox::warning(NULL, "QProcess Error", process->errorString());
        return;
    }
}



void MainWindow::on_pBSelected_clicked()
{
    if (ui->tableWidget->currentRow() != 0) {
        if (ui->tableWidget->model()->index(ui->tableWidget->currentRow() - 1, 4).data(0).toString() != "Y") {
            QMessageBox::warning(NULL, "Version Update", "Update Older Version");
            return;
        }
    }

    if (ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 4).data(0).toString().isEmpty()) {
        #if defined(Q_OS_WIN)
            updateSqlWindows();
        #elif defined(Q_OS_LINUX)
            updateSqlRow();
        #endif
    }
}



void MainWindow::on_pBSql_clicked()
{
    QFile mFile(":/Sql/Sql/"+ui->tableWidget->model()->index(ui->tableWidget->currentRow(), 0).data(0).toString()+".sql");
    if(!mFile.open(QFile::ReadOnly | QFile::Text)){
        qDebug() << "could not open file for read";
        return;
    }

    QTextStream in(&mFile);
    QString queryStr(in.readAll());
    ui->textEdit->setText(queryStr);
    ui->textEdit->show();
    mFile.close();
}

