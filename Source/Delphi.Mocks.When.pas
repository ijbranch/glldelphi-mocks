{***************************************************************************}
{                                                                           }
{           Delphi.Mocks                                                    }
{                                                                           }
{           Copyright (C) 2011 Vincent Parrett                              }
{           Modified (C) 2026 Ian Branch (GITLAK Software)                  }
{                                                                           }
{           http://www.finalbuilder.com                                     }
{                                                                           }
{                                                                           }
{***************************************************************************}
{                                                                           }
{  Licensed under the Apache License, Version 2.0 (the "License");          }
{  you may not use this file except in compliance with the License.         }
{  You may obtain a copy of the License at                                  }
{                                                                           }
{      http://www.apache.org/licenses/LICENSE-2.0                           }
{                                                                           }
{  Unless required by applicable law or agreed to in writing, software      }
{  distributed under the License is distributed on an "AS IS" BASIS,        }
{  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. }
{  See the License for the specific language governing permissions and      }
{  limitations under the License.                                           }
{                                                                           }
{***************************************************************************}

unit Delphi.Mocks.When;

interface

uses
  Delphi.Mocks;

type
  /// <summary>The When step of a setup: holds the mocked instance, already in setup mode.</summary>
  TWhen<T> = class(TInterfacedObject,IWhen<T>)
  private
   /// <summary>The mocked instance.</summary>
   FProxy : T;
   /// <summary>The proxy whose setup this step continues, held so that its last reference is released after this
   /// step is freed ( see <c>_Release</c> ).</summary>
   FOwner : IInterface;
  protected
   /// <summary>Returns the mocked instance; the next call on it completes the setup.</summary>
   /// <returns>The mocked instance.</returns>
   function When : T;
   /// <summary>Releases a reference; on the last, frees the step first and only then lets go of the proxy.</summary>
   /// <returns>The reference count left.</returns>
   /// <remarks>The proxy reports a setup abandoned on a non-virtual method by raising from its own release, when
   /// the statement's last temporary reference goes.  Raised while the compiler was releasing the statement's
   /// temporaries one by one, it skipped those after it, and this step leaked ( 48 bytes ) whenever it came later.
   /// Holding the proxy makes this step's release the last or come before it, and freeing the step before letting
   /// go means the raise can no longer cut short its destruction.</remarks>
   /// <exception cref="EMockSetupException">This release ends a setup abandoned on a method that is not virtual.
   /// </exception>
   function _Release : Integer; stdcall;
  public
    /// <summary>Creates the step.</summary>
    /// <param name="AProxy">The mocked instance.</param>
    /// <param name="AOwner">The proxy whose setup this step continues.</param>
    constructor Create(const AProxy : T; const AOwner : IInterface);
    /// <summary>Releases the mocked instance.</summary>
    destructor Destroy;override;
  end;

implementation

{ TWhen<T> }

constructor TWhen<T>.Create(const AProxy: T; const AOwner : IInterface);
begin
  FProxy := AProxy;
  FOwner := AOwner;
end;

destructor TWhen<T>.Destroy;
begin
  FProxy := Default(T);
  FOwner := nil;
  inherited;
end;

function TWhen<T>._Release: Integer;
var
  owner : IInterface;
begin
  //Keeps the proxy past this step's destruction: the release that may raise is the one at the end of this routine
  owner := FOwner;
  result := inherited _Release;
end;

function TWhen<T>.When: T;
begin
  result := FProxy;
end;

end.
