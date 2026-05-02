unit uMoveConfig;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, DCOSUtils, uGlobsPaths;

implementation

const
  PortableConfigFileName = 'doublecmd.inf';
  ConfigFileMask = '*.cache;*.cfg;*.err;*.json;*.inf;*.ini;*.scf;*.txt;*.xml';
  UpdaterConfigFileName = 'dcupdater.ini';
  VisualElementsManifestFileName = 'doublecmd.visualelementsmanifest.xml';

function EnsureDirectoryExists(const DirectoryName: String): Boolean;
begin
  Result := mbDirectoryExists(DirectoryName) or mbCreateDir(DirectoryName);
end;

function IsExcludedConfigFile(const ConfigFileName: String): Boolean;
begin
  Result := (ConfigFileName = UpdaterConfigFileName) or
            (ConfigFileName = VisualElementsManifestFileName);
end;

procedure MoveConfigFile(const ConfigFileName: String);
begin
  mbRenameFile(gpExePath + ConfigFileName, gpGlobalCfgDir + ConfigFileName);
end;

procedure MoveConfigFiles;
var
  Index: Integer;
  ConfigFileName: String;
  ConfigFileList: TStringList;
begin
  ConfigFileList := FindAllFiles(gpExePath, ConfigFileMask);
  try
    for Index := 0 to ConfigFileList.Count - 1 do
    begin
      ConfigFileName := ExtractFileName(ConfigFileList[Index]);

      if not IsExcludedConfigFile(ConfigFileName) then
      begin
        MoveConfigFile(ConfigFileName);
      end;
    end;
  finally
    ConfigFileList.Free;
  end;
end;

procedure Initialize;
var
  ConfigDirectory: String;
begin
  // Double Commander Portable
  // Move settings from executable directory to 'settings' subdirectory
  if not mbFileExists(gpExePath + PortableConfigFileName) then
  begin
    Exit;
  end;

  ConfigDirectory := ExcludeTrailingBackslash(gpGlobalCfgDir);

  if EnsureDirectoryExists(ConfigDirectory) then
  begin
    MoveConfigFiles;
  end;
end;

initialization
  Initialize;

end.