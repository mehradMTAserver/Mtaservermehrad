# Abzar Backup Windows (`backup_tool.bat`)

In script ba **Batch Windows** neveshte shode va kamelan finglish ast.

## Vizhegiha
- Zakhire tanzimat mabda/maghsad dar file `backup_config.txt`
- Backup fori ba dastoor `backup-now`
- Backup khodkar:
  - har N daghighe
  - ya roozane dar sa'at `HH:MM`
- Menu adadi be soorat finglish
- Sabt tarikhche har backup dar `backup_history.log`
- Dar har backup, **kol poshe mabda** dakhele backup copy mishavad.

## Nahve ejra
Dar CMD windows:

```bat
backup_tool.bat
```
ya:
```bat
backup_tool.bat --menu
```

## Dastoorhaye mostaghim
```bat
backup_tool.bat setup
backup_tool.bat backup-now
backup_tool.bat run-auto
```

## Sakhtar backup
Baraye har ejra yek poshe ba timestamp sakhte mishavad:

`backup_<source_name>_YYYYMMDD_HHMMSS`

Va dakhel an, khode poshe mabda ham sakhte mishavad:

`backup_<source_name>_YYYYMMDD_HHMMSS\<source_name>\...`

## Filehaye khorooji
- `backup_config.txt` -> tanzimat zakhire shode
- `backup_history.log` -> tarikhche movafagh/namovafagh backupha
