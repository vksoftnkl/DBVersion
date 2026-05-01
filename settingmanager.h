#include <QApplication>
#include <QDir>
#include <QSettings>

static class SettingsManager
{
public:
    void write(const QString & key, const QVariant & variant)
    {
        QSettings *settings = new QSettings(QCoreApplication::applicationDirPath().append("/AppConfig.ini"), QSettings::IniFormat);
        settings->setValue(key, variant);
    }

    QVariant read(const QString & key) const
    {
        QSettings *settings = new QSettings(QCoreApplication::applicationDirPath().append("/AppConfig.ini"), QSettings::IniFormat);
        return settings->value(key);
    }
}SettingMgr;
