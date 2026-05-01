#include "copyexe.h"
#include "ui_copyexe.h"

#include <QFileDialog>
#include <QMessageBox>
#include <QDebug>

#include <settingmanager.h>
#include <IniConstants.h>

CopyExe::CopyExe(QWidget *parent) :
    QDialog(parent),
    ui(new Ui::CopyExe)
{
    ui->setupUi(this);

    QStringList iplist = SettingMgr.read(DBConstants.IPList).toString().split("&&");
    qDebug() << SettingMgr.read(DBConstants.IPList).toString();
    for (int i = 0;i < iplist.count();i++) {
        ui->tableWidget->insertRow(ui->tableWidget->rowCount());
        ui->tableWidget->setItem(ui->tableWidget->rowCount()-1, 1, new QTableWidgetItem(iplist.at(i)));
    }
}

CopyExe::~CopyExe()
{
    delete ui;
}

void CopyExe::on_tBtnLocation_clicked()
{
    QString fileName = QFileDialog::getOpenFileName(this, "Open File", QDir::homePath(), tr("(*)"));
    ui->lELocation->setText(fileName);
}


void CopyExe::on_tBtnTransfer_clicked()
{
    QStringList commands;
    commands << ui->lELocation->text();
    commands << ui->tableWidget->model()->index(ui->tableWidget->currentIndex().row(), 1).data(0).toString();

    process = new QProcess(this);
    process->start("scp", commands);
    connect(process, SIGNAL(finished(int)), this, SLOT(readStdOut(int)));
}

void CopyExe::readStdOut(int /*exitCode*/)
{
    QString ErrorString = process->readAllStandardError();

    if (ErrorString.isEmpty()) {
        QMessageBox::warning(NULL, "Copy", "Copied Sucessfully");
        ui->tableWidget->setItem(ui->tableWidget->currentRow(), 0, new QTableWidgetItem("Copied"));
        ui->tableWidget->item(ui->tableWidget->currentRow(), 0)->setBackgroundColor(QColor(Qt::green));
    } else {
        QMessageBox::warning(NULL, "Sql Error", ErrorString);
    }
}
