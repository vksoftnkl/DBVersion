#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QStyledItemDelegate>
#include <QApplication>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QProcess>
#include <QFile>

QT_BEGIN_NAMESPACE
namespace Ui { class MainWindow; }
QT_END_NAMESPACE

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    MainWindow(QWidget *parent = nullptr);
    ~MainWindow();

private slots:
    void on_pBSelected_clicked();

    void on_pBSql_clicked();

    void readStdOut(int exitCode);

    void updateSqlRow();

    void updateSqlWindows();

    void insertVersion(QString vNo, QString vDate, QString desc);

    void on_pBPopulate_clicked();

private:
    Ui::MainWindow *ui;

    QProcess *process;

signals:
    void nextRow(int row);
};


class DBVersionDelegate : public QStyledItemDelegate
{
    Q_OBJECT

public:
    DBVersionDelegate(QObject *parent)
    : QStyledItemDelegate(parent)
    {
    }

protected slots:
    void paint(QPainter *painter, const QStyleOptionViewItem &option, const QModelIndex &index) const
    {
        Q_ASSERT(index.isValid());
        QStyleOptionViewItem opt = option;
        initStyleOption(&opt, index);

        if (index.model()->index(index.row(), 4).data(0).toString() == "Y")
            opt.backgroundBrush = QBrush(QColor("#90EE90"));

        const QWidget *widget = option.widget;
        QStyle *style = (opt.state & QStyle::State_Selected) ? widget->style() : QApplication::style();
        style->drawControl(QStyle::CE_ItemViewItem, &opt, painter, widget);
    }
};
#endif // MAINWINDOW_H
