#ifndef COPYEXE_H
#define COPYEXE_H

#include <QDialog>
#include <QProcess>

namespace Ui {
class CopyExe;
}

class CopyExe : public QDialog
{
    Q_OBJECT

public:
    explicit CopyExe(QWidget *parent = nullptr);
    ~CopyExe();

private slots:
    void on_tBtnLocation_clicked();

    void on_tBtnTransfer_clicked();

    void readStdOut(int /*exitCode*/);

private:
    Ui::CopyExe *ui;

    QProcess *process;
};

#endif // COPYEXE_H
