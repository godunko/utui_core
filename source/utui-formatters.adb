--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

package body uTUI.Formatters is

   --------------------
   -- Format_Integer --
   --------------------

   procedure Format_Integer
     (Value   :        Integer_Type;
      Profile :        Integer_Options;
      Output  : in out Code_Point_Array;
      First   : out    Positive_32;
      Status  : out    Format_Status)
   is
      Zero      : constant Unsigned_32 := Unsigned_32 (Profile.Zero_Digit);
      Remaining : Integer_Type'Base := Value;
      Position  : Natural_32 := 0;
      Count     : Natural_32 := 0;
      Digit     : Unsigned_32;
      Grouping  : Boolean :=
        Profile.Grouping.Primary_Group /= 0
          and then Profile.Grouping.Separator in Code_Point;
      In_Group  : Natural := Profile.Grouping.Primary_Group;

      procedure Prepend (Item : Code_Point);
      --  Store one character, or set Truncated when the buffer is full.

      -------------
      -- Prepend --
      -------------

      procedure Prepend (Item : Code_Point) is
      begin
         if Position < Output'First then
            Status := Truncated;

         else
            Output (Position) := Item;
            First := Position;
            Position := Position - 1;
         end if;
      end Prepend;

   begin
      First  := Output'Last + 1;
      Status := Success;

      if Zero > Unsigned_32 (Code_Point'Last) - 9 then
         Status := Invalid_Configuration;

         return;
      end if;

      if Value = 0 and then Profile.Minimum_Digits = 0 then
         return;
      end if;

      if Output'Length = 0 then
         Status := Truncated;

         return;
      end if;

      Position := Output'Last;

      loop
         --  Take the absolute value of the remainder only, so that the most
         --  negative value of Integer_Type can also be formatted.

         Digit := Unsigned_32 (abs (Remaining rem 10));
         Remaining := Remaining / 10;

         Prepend (Code_Point (Zero + Digit));

         if Status = Truncated then
            return;
         end if;

         Count := @ + 1;

         exit when Remaining = 0 and then Count >= Profile.Minimum_Digits;

         if Grouping then
            In_Group := In_Group - 1;

            if In_Group = 0 then
               Prepend (Profile.Grouping.Separator);

               if Status = Truncated then
                  return;
               end if;

               In_Group := Profile.Grouping.Secondary_Group;
               Grouping := In_Group /= 0;
            end if;
         end if;
      end loop;

      if Value < 0 then
         Prepend (Profile.Minus_Sign);

      elsif Profile.Sign = Always then
         Prepend (Profile.Plus_Sign);

      elsif Profile.Sign = Space then
         Prepend (Profile.Fill_Sign);
      end if;
   end Format_Integer;

end uTUI.Formatters;
