--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Number formatters

package uTUI.Formatters
  with Pure, No_Elaboration_Code_All
is

   type Base_Kind is range 2 .. 16;

   type Sign_Mode is
     (Negative_Only, --  '-' only when < 0
      Always,        --  '+' or '-'
      Space);        --  ' ' for >= 0, '-' for < 0

   type Format_Status is
     (Success,
      Truncated,
      Invalid_Configuration);

   type Grouping_Policy is record
      Separator       : uTUI.Code_Point'Base := uTUI.Code_Point'Base'Last;
      --  Groups separator, `'Last` is used to disable grouping
      --  Grouping is disabled unless Separator is in Code_Point'Range.
      Primary_Group   : Natural              := 0;
      Secondary_Group : Natural              := 0;
   end record;
   --  CLDR-style grouping model:
   --  * Primary_Group = 0   -> grouping disabled
   --  * Primary_Group > 0, Secondary_Group = 0 ->
   --    only the first group (e.g., 3)
   --  * Primary_Group > 0, Secondary_Group > 0 ->
   --    first group from the right, then Secondary_Group repeats
   --    (e.g., 3 and 2 -> 10,00,00,000)

   No_Grouping : constant Grouping_Policy :=
     (Separator       => uTUI.Code_Point'Base'Last,
      Primary_Group   => 0,
      Secondary_Group => 0);

   type Integer_Options is record
      Minimum_Digits : Natural_32      := 1;
      --  Minimum number of digits to output, adding leading zeroes if
      --  necessary. Zero suppresses all output when formatting a zero value.

      Sign           : Sign_Mode       := Negative_Only;
      --  Sign mode.

      Minus_Sign     : uTUI.Code_Point := uTUI.HYPHEN_MINUS;
      --  Code point used for the minus sign.

      Plus_Sign      : uTUI.Code_Point := uTUI.PLUS_SIGN;
      --  Code point used for the plus sign.

      Fill_Sign      : uTUI.Code_Point := uTUI.SPACE;
      --  Code point used for the fill sign.

      Zero_Digit     : uTUI.Code_Point := uTUI.DIGIT_ZERO;
      --  Code point of '0'; the other nine digits immediately follow it.

      Grouping       : Grouping_Policy := No_Grouping;
      --  Grouping policy for the digits.
   end record;

   generic
      type Integer_Type is range <>;

   procedure Format_Integer
     (Value   :        Integer_Type;
      Profile :        Integer_Options;
      Output  : in out Code_Point_Array;
      First   : out    Positive_32;
      Status  : out    Format_Status);
   --  Write the decimal representation to Output (First .. Output'Last).

end uTUI.Formatters;
