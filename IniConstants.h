#ifndef INICONSTANTS_H
#define INICONSTANTS_H
#include <QString>

const class DBConstants
{
    public:
        QString ConnectionString = "/DBConnection/ConnectionString";
        QString IPList = "/DBConnection/IPList";

} DBConstants;

const class PCConstants
{
    public:
        QString Style = "/PCDetails/Style";
        QString Font = "/PCDetails/FontFamily";
        QString RegionalFont = "/PCDetails/RegionalFontFamily";
        QString FontSize = "/PCDetails/FontSize";
} PCConstants;

#endif // INICONSTANTS_H
